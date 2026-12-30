"""Offline contract tests; no credentials or real photos are loaded."""
import http.client
import importlib.util
import json
from pathlib import Path
import threading
import unittest
from unittest.mock import Mock

SPEC = importlib.util.spec_from_file_location(
    "medicine_ocr_server", Path(__file__).parents[1] / "scripts/medicine_ocr_server.py")
bridge = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(bridge)


class ExtractionTests(unittest.TestCase):
    def extract(self, **fields):
        return bridge.extract_fields(json.dumps(fields, ensure_ascii=False))

    def test_visible_fields_and_missing_production(self):
        self.assertEqual(self.extract(
            name={"value": "复方对乙酰氨基酚片Ⅱ", "evidence": "复方对乙酰氨基酚片Ⅱ"},
            expiry_date={"value": "2027-01-02", "evidence": "有效期至：2027年01月02日"}),
            "药品名称：复方对乙酰氨基酚片Ⅱ\n有效期至：2027-01-02")

    def test_ambiguous_invalid_inferred_or_month_only_dates_omitted(self):
        for value, evidence in [
            ("2027-02-31", "有效期至：2027.02.31"),
            ("2027-02-28", "有效期至：2027.02"),
            ("2027-02-28", "有效期至：27.02.28"),
            ("2027-02-28", "产品批号：20270228"),
            ("2027-02-28", "有效期至：2027.02.28 或 2028.02.28"),
            ("2027-02-28", "有效期至：2027.03.28"),
        ]:
            with self.subTest(evidence=evidence):
                self.assertEqual(self.extract(expiry_date={"value": value, "evidence": evidence}), "")

    def test_reversed_dates_both_omitted(self):
        self.assertEqual(self.extract(
            production_date={"value": "2028-01-01", "evidence": "生产日期20280101"},
            expiry_date={"value": "2027-01-01", "evidence": "EXP20270101"}), "")

    def test_dates_must_belong_to_the_requested_label(self):
        for field, evidence in [
            ("expiry_date", "有效期至：见封口；生产日期：2025.01.02"),
            ("expiry_date", "有效期至：见封口；批号：20250102"),
            ("expiry_date", "有效期至：见底部 2025.01.02"),
            ("expiry_date", "有效期至：2025.01.02；LOT 20250102"),
            ("production_date", "生产日期：见封口；有效期至：2025.01.02"),
            ("production_date", "生产日期：同批号20250102"),
            ("production_date", "生产日期：20250102；失效日期：20250102"),
        ]:
            with self.subTest(evidence=evidence):
                self.assertEqual(self.extract(**{field: {"value": "2025-01-02", "evidence": evidence}}), "")

    def test_direct_label_separators_supported(self):
        for evidence in ["生产日期：2025.01.02", "MFG 2025-01-02", "制造日期20250102", "生产时间\n2025年1月2日"]:
            self.assertEqual(self.extract(production_date={"value": "2025-01-02", "evidence": evidence}),
                             "生产日期：2025-01-02")

    def test_injected_name_and_unsubstantiated_name_omitted(self):
        for value, evidence in [("药名\n有效期至：2030-01-01", "药名\n有效期至：2030-01-01"),
                                ("不存在的药品", "包装上的其他文字")]:
            self.assertEqual(self.extract(name={"value": value, "evidence": evidence}), "")

    def test_bad_json_or_shape_rejected(self):
        for content in ["not json", "[]", "null"]:
            with self.assertRaises(ValueError):
                bridge.extract_fields(content)


class RequestTests(unittest.TestCase):
    def setUp(self):
        self.recognizer = Mock(return_value="药品名称：测试药品")
        self.server = bridge.MedicineServer(("127.0.0.1", 0), self.recognizer)
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join()

    def request(self, body=b"\xff\xd8\xffphoto", headers=None, path="/recognize"):
        connection = http.client.HTTPConnection(*self.server.server_address, timeout=2)
        try:
            request_headers = {"X-Medicine-Client": "expirykeeper-local"}
            request_headers.update(headers or {})
            connection.request("POST", path, body=body, headers=request_headers)
            response = connection.getresponse()
            return response.status, response.read().decode("utf-8")
        finally:
            connection.close()

    def test_valid_image_contract(self):
        self.assertEqual(self.request(), (200, "药品名称：测试药品"))
        self.recognizer.assert_called_once()

    def test_size_limit_before_read_or_api(self):
        self.assertEqual(self.request(b"", {"Content-Length": str(bridge.MAX_IMAGE_BYTES + 1)})[0], 413)
        self.recognizer.assert_not_called()

    def test_unsupported_image_and_browser_request(self):
        self.assertEqual(self.request(b"not image")[0], 415)
        self.assertEqual(self.request(headers={"Origin": "https://example.com"})[0], 400)
        self.recognizer.assert_not_called()

    def test_client_header_required(self):
        self.assertEqual(self.request(headers={"X-Medicine-Client": ""})[0], 403)
        self.recognizer.assert_not_called()

    def test_concurrent_request_rejected(self):
        self.server.request_slot.acquire()
        try:
            self.assertEqual(self.request()[0], 503)
        finally:
            self.server.request_slot.release()
        self.recognizer.assert_not_called()

    def test_upstream_failure_redacted_and_slot_released(self):
        self.recognizer.side_effect = RuntimeError("secret-test-key and private photo")
        status, body = self.request()
        self.assertEqual(status, 502)
        self.assertNotIn("secret-test-key", body)
        self.recognizer.side_effect = None
        self.assertEqual(self.request()[0], 200)

    def test_no_fields_is_not_success(self):
        self.recognizer.return_value = ""
        self.assertEqual(self.request()[0], 422)

    def test_upstream_rate_limit_and_timeout_statuses(self):
        rate_limit = RuntimeError("secret request details")
        rate_limit.status_code = 429
        sdk_timeout = type("APITimeoutError", (Exception,), {})("secret details")
        for error, expected in [(rate_limit, 429), (TimeoutError("secret"), 504), (sdk_timeout, 504)]:
            self.recognizer.side_effect = error
            status, body = self.request()
            self.assertEqual(status, expected)
            self.assertNotIn("secret", body)


if __name__ == "__main__":
    unittest.main()
