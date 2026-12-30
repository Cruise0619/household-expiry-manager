package ohos_app_cangjie_common_library.services

public class MedicineTextDraft {
    public var name: String = ""
    public var productionDate: String = ""
    public var expiryDate: String = ""
    public var warning: String = "识别可能有误，请逐项对照包装核对；规格不是库存数量。"
}

private func afterMedicineLabel(line: String, label: String): String {
    if (!line.startsWith(label)) { return "" }
    line[label.size..line.size].trimAscii().replace("：", ":").trimStart(":").trimAscii()
}

// Only explicit, same-line field labels are accepted. Unlabelled dates and batch numbers are never guessed.
public func extractMedicineText(raw: String): MedicineTextDraft {
    let result = MedicineTextDraft()
    var nameConflict = false
    var dateConflict = false
    var incompleteDate = false
    var productionConflict = false
    var productionIncomplete = false
    for (original in raw.replace("\r\n", "\n").replace("\r", "\n").split("\n")) {
        let line = original.replace("　", " ").trimAscii().replace("【", "").replace("】", ":").replace("：", ":")
        for (label in ["通用名称", "药品名称", "品名"]) {
            let candidate = afterMedicineLabel(line, label)
            if (candidate != "" && candidate.size <= 180 && !candidate.contains(":") &&
                !candidate.contains("生产日期") && !candidate.contains("有效期") && !candidate.contains("规格")) {
                if (result.name != "" && result.name != candidate) { nameConflict = true }
                result.name = candidate
            }
        }
        for (label in ["生产日期", "生产时间", "制造日期", "mfg:", "mfg ", "mfd:", "mfd "]) {
            let candidate = afterMedicineLabel(line.toAsciiLower(), label)
            if (candidate == "") { continue }
            let normalized = normalizePrintedDate(candidate)
            if (normalized == "") { productionIncomplete = true } else {
                if (result.productionDate != "" && result.productionDate != normalized) { productionConflict = true }
                result.productionDate = normalized
            }
        }
        for (label in ["有效期至", "有效期截止", "失效日期", "到期日期", "过期日期", "exp:", "exp "]) {
            let candidate = afterMedicineLabel(line.toAsciiLower(), label)
            if (candidate == "") { continue }
            let normalized = normalizePrintedDate(candidate)
            if (normalized != "") {
                if (result.expiryDate != "" && result.expiryDate != normalized) { dateConflict = true }
                result.expiryDate = normalized
            } else {
                incompleteDate = true
                result.warning = "有效期不完整或格式不明确（可能仅标注年月），请按包装说明人工确认具体日期；不会自动补月末。"
            }
        }
    }
    if (nameConflict) {
        result.name = ""
        result.warning = "识别到多个不同药品名称，请手动核对名称和日期。"
    }
    if (dateConflict) {
        result.expiryDate = ""
        result.warning = "识别到多个不同有效期，请手动核对；生产日期不能当作有效期。"
    }
    if (incompleteDate) {
        result.expiryDate = ""
        result.warning = "有效期不完整或含不明确的日期，请对照包装确认；年月不会自动补月末，生产日期不能当有效期。"
    }
    if (productionConflict || productionIncomplete) {
        result.productionDate = ""
        result.warning += " 生产日期不完整或存在冲突，请对照原文填写，不自动补全。"
    }
    if (result.productionDate != "" && result.expiryDate != "" && result.productionDate > result.expiryDate) {
        result.productionDate = ""
        result.expiryDate = ""
        result.warning += " 生产日期晚于有效期，请重新核对两个日期。"
    }
    result
}

// Accept explicit year-first print formats only; never guess DD/MM vs MM/DD.
private func normalizePrintedDate(value: String): String {
    var cleaned = value.replace("年", "-").replace("月", "-").replace("日", "")
        .replace(".", "-").replace("/", "-").trimAscii()
    if (cleaned.size == 8 && !cleaned.contains("-")) {
        cleaned = cleaned[0..4] + "-" + cleaned[4..6] + "-" + cleaned[6..8]
    }
    ExpirationService().normalizeDate(cleaned)
}
