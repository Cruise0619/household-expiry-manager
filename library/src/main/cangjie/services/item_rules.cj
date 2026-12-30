package ohos_app_cangjie_common_library.services

public class ItemRules {
    public func validationMessage(name: String, category: String, quantity: String, date: String, productionDate!: String = ""): String {
        if (name.trimStart(" \t\r\n　").isEmpty()) { return "请输入药品名称" }
        if (name.toRuneArray().size > 80) { return "药品名称过长，请控制在 80 个字以内" }
        if (category.trimStart(" \t\r\n　").isEmpty() || category.size > 120) { return "请选择有效分类" }
        let amount = quantity.replace("　", " ").trimAscii()
        if (amount.isEmpty() || amount.size > 60) { return "请输入数量和单位，例如 1 盒" }
        var positive = false
        var decimal = false
        var suffix = false
        var hasUnit = false
        var digits: Int64 = 0
        var fractionalDigits: Int64 = 0
        for (byte in amount.toArray()) {
            if (suffix) {
                if (byte < 128 && byte != 32 && !(byte >= 65 && byte <= 90) && !(byte >= 97 && byte <= 122)) {
                    return "数量格式无效，例如 1 盒或 0.5 瓶"
                }
                if (byte != 32) { hasUnit = true }
                continue
            }
            if (byte >= 48 && byte <= 57) {
                digits += 1
                if (decimal) { fractionalDigits += 1 }
                if (byte > 48) { positive = true }
            } else if (byte == 46 && digits > 0 && !decimal) {
                decimal = true
            } else {
                suffix = true
                if (byte < 128 && byte != 32 && !(byte >= 65 && byte <= 90) && !(byte >= 97 && byte <= 122)) {
                    return "数量格式无效，例如 1 盒或 0.5 瓶"
                }
                if (byte != 32) { hasUnit = true }
            }
        }
        if (!positive || (decimal && fractionalDigits == 0)) {
            return "数量须以大于 0 的数字开头，例如 1 盒或 0.5 瓶"
        }
        if (!hasUnit) { return "请填写数量单位，例如 1 盒或 0.5 瓶" }
        if (ExpirationService().normalizeDate(date).isEmpty()) { return "请输入有效日期，格式为 YYYY-MM-DD" }
        if (!productionDate.trimAscii().isEmpty()) {
            let produced = ExpirationService().normalizeDate(productionDate)
            if (produced.isEmpty()) { return "请输入有效生产日期，格式为 YYYY-MM-DD" }
            if (produced > ExpirationService().normalizeDate(date)) { return "生产日期不能晚于有效期至" }
        }
        ""
    }
}

