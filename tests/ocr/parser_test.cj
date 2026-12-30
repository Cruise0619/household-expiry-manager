package ohos_app_cangjie_common_library.services

func checkText(raw: String, name: String, date: String, label: String): Unit {
    let draft = extractMedicineText(raw)
    if (draft.name != name || draft.expiryDate != date || draft.warning.isEmpty()) {
        throw Exception("FAILED: ${label}; name=${draft.name}, expiry=${draft.expiryDate}")
    }
    println("PASS ${label}")
}

main(): Int64 {
    checkText("通用名称：布洛芬胶囊\n有效期至：2028年2月29日", "布洛芬胶囊", "2028-02-29", "explicit labelled fields")
    checkText("【药品名称】维生素C片\r\nEXP: 2027/3/2", "维生素C片", "2027-03-02", "brackets CRLF EXP")
    checkText("品名: 药片\rexp 2027.03.02", "药片", "2027-03-02", "CR and lower case expiry")
    checkText("生产日期:2026-12-25\n批号:20271225\n2028-01-01", "", "", "never infer unlabelled expiry")
    checkText("有效期:24个月", "", "", "never calculate from shelf life")
    checkText("有效期至:2027-02", "", "", "never invent end of month")
    checkText("有效期至:2027-02-29", "", "", "invalid calendar date")
    checkText("有效期至:2028-02-29\n有效期至:2029-02-28", "", "", "conflicting expiry")
    checkText("有效期至:2028-02-29\n有效期至:2028-02", "", "", "incomplete evidence overrides complete date")
    checkText("通用名称:甲\n药品名称:乙", "", "", "conflicting names")
    checkText("药品名称:甲 规格:10片", "", "", "combined metadata not a name")
    checkText("有效期至:2028-02-29 批号:123", "", "", "ambiguous suffix")
    checkText("有效期至:03/04/2028", "", "", "ambiguous locale date")
    checkText("通用名称:甲\n通用名称:甲\n有效期至:2028-2-29\n有效期至:2028-02-29", "甲", "2028-02-29", "duplicate evidence")
    checkText("", "", "", "empty OCR")
    checkText("药品名称：复方对乙酰氨基酚片(Ⅱ)\n有效期至：2028-11-21",
        "复方对乙酰氨基酚片(Ⅱ)", "2028-11-21", "merge name and expiry from two photos")
    checkText("药品名称：甲\n药品名称：乙\n有效期至：2028-11-21", "", "2028-11-21",
        "conflicting names across photos")
    checkDates("生产日期:2026年8月31日\n有效期至:2028/08/31", "2026-08-31", "2028-08-31")
    checkDates("MFG:20260831\nEXP:20280831", "2026-08-31", "2028-08-31")
    checkDates("生产时间:2026.08.31\n过期日期:2028-08-31", "2026-08-31", "2028-08-31")
    checkDates("生产日期:2026-08\n有效期至:2028-08-31", "", "2028-08-31")
    checkDates("生产日期:2026-02-30", "", "")
    checkDates("生产日期:2026-08-31\n生产日期:2026-09-01", "", "")
    checkDates("生产日期:2029-08-31\n有效期至:2028-08-31", "", "")
    checkDates("批号:20260831\n有效期:24个月", "", "")
    checkDates("MFG 2026-08-31\nEXP 2028-08", "2026-08-31", "")
    let rules = ItemRules()
    if (rules.validationMessage("药品", "其他药品", "1 盒", "2028-08-31", productionDate: "2029-01-01") == "") {
        throw Exception("Reversed dates accepted")
    }
    if (rules.validationMessage("药品", "其他药品", "1 盒", "2028-08-31", productionDate: "2026-02-30") == "") {
        throw Exception("Invalid production date accepted")
    }
    if (rules.validationMessage("药品", "其他药品", "1 盒", "2028-08-31", productionDate: "2026-08-31") != "") {
        throw Exception("Valid production date rejected")
    }
    println("OCR parser regression tests passed")
    0
}

func checkDates(raw: String, produced: String, expires: String): Unit {
    let draft = extractMedicineText(raw)
    if (draft.productionDate != produced || draft.expiryDate != expires) {
        throw Exception("Date separation failed: ${raw}")
    }
    println("PASS separate production/expiry dates")
}
