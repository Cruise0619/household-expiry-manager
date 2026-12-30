package ohos_app_cangjie_common_library.services

import kit.CoreFileKit.*
import ohos.net.http.*
import ohos.base.launch
import std.collection.HashMap
import ohos_app_cangjie_common_library.models.*

// Development backend is reachable only through the local hdc reverse tunnel.
// Credentials and the external HTTPS request stay on the developer's computer.
public func recognizeMedicineViaBackend(uri: String, callback: (MedicineCaptureResult) -> Unit): Unit {
    spawn {
        let result = MedicineCaptureResult()
        result.imageUri = uri
        try {
            let file = FileIo.open(uri)
            var bytes: Array<Byte> = []
            try {
                let size = FileIo.stat(file.fd).size
                if (size <= 0 || size > 8 * 1024 * 1024) {
                    throw Exception("Image size outside allowed range")
                }
                bytes = Array<Byte>(size, repeat: 0)
                if (FileIo.read(file.fd, bytes) != size) { throw Exception("Incomplete image read") }
            } finally { FileIo.close(file) }
            let headers = HashMap<String, String>()
            headers.add("Content-Type", if (uri.toAsciiLower().endsWith(".png")) { "image/png" } else { "image/jpeg" })
            headers.add("X-Medicine-Client", "expirykeeper-local")
            let request = createHttp()
            try {
                let options = HttpRequestOptions(method: RequestMethod.Post,
                    extraData: HttpData.ArrayData(bytes), expectDataType: HttpDataType.StringValue,
                    usingCache: false, header: headers, connectTimeout: 5000, readTimeout: 75000,
                    maxLimit: 64000)
                request.request("http://127.0.0.1:18765/recognize", options, { error, response =>
                    try {
                        if (error.isSome()) {
                            result.message = "无法连接电脑识别服务或请求超时，请检查服务和连接后重试"
                        } else if (let Some(value) <- response) {
                            if (value.responseCode == 200) {
                                match (value.result) {
                                    case HttpData.StringData(raw) =>
                                        let draft = extractMedicineText(raw)
                                        if (draft.name == "" && draft.productionDate == "" && draft.expiryDate == "") {
                                            result.message = "没有识别到清晰的药名或日期，请换图或手动填写"
                                        } else {
                                            result.status = "success"
                                            result.message = "已自动填写可辨认的信息，请核对；空白字段需补拍或手动填写"
                                            result.rawText = raw
                                            result.name = draft.name
                                            result.productionDate = draft.productionDate
                                            result.expiryDate = draft.expiryDate
                                            result.warning = draft.warning
                                        }
                                    case _ => result.message = "识别服务返回格式错误，请重试"
                                }
                            } else if (value.responseCode == 422) {
                                result.status = "empty"
                                result.message = "没有识别到清晰的药名或日期，请换图或手动填写"
                            } else {
                                result.message = match (value.responseCode) {
                                    case 429 => "识别服务限流，请稍后重试"
                                    case 503 => "识别服务正忙或尚未配置，请稍后重试"
                                    case 504 => "识别服务超时，请稍后重试"
                                    case 413 => "照片过大，请使用小于 8 MB 的图片"
                                    case _ => "识别服务暂不可用，请检查电脑服务后重试"
                                }
                            }
                        }
                    } catch (_: Exception) {
                        result.message = "无法读取识别结果，请重试或手动填写"
                    } finally { request.destroy() }
                    launch({ => callback(result) })
                })
            } catch (_: Exception) {
                request.destroy()
                result.message = "无法启动识别请求，请检查网络权限和电脑服务"
                launch({ => callback(result) })
            }
        } catch (_: Exception) {
            result.message = "无法读取照片，或照片超过 8 MB，请重新选择"
            launch({ => callback(result) })
        }
    }
}
