package ohos_app_cangjie_common_library.services

import std.time.DateTime
import std.time.Month

func check(condition: Bool, label: String): Unit {
    if (!condition) { throw Exception("FAILED: ${label}") }
    println("PASS ${label}")
}

main(): Int64 {
    let dates = ExpirationService()
    check(dates.normalizeDate("2026-2-3") == "2026-02-03", "legacy date normalization")
    check(dates.normalizeDate("2000-2-29") == "2000-02-29", "400-year leap")
    check(dates.normalizeDate("1900-2-29") == "", "century non-leap")
    check(dates.normalizeDate("2026-2-29") == "", "non leap February")
    check(dates.normalizeDate("2024-2-29") == "2024-02-29", "leap February")
    check(dates.normalizeDate("2026-04-31") == "", "month boundary")
    check(dates.normalizeDate("2026-00-01") == "", "invalid month")
    check(dates.normalizeDate("2026-01-00") == "", "invalid day")
    check(dates.normalizeDate("0000-01-01") == "", "invalid year")
    check(dates.normalizeDate("2026-01-01-extra") == "", "trailing content")
    check(dates.normalizeDate("2026-1x-01") == "", "non-digit content")
    check(dates.normalizeDate("2035-December-27") == "2035-12-27", "legacy English month")
    check(dates.normalizeDate("2027-dec-1") == "2027-12-01", "case-insensitive English month")
    check(dates.normalizeDate("2027-Sept-1") == "2027-09-01", "English month abbreviation")
    check(dates.normalizeDate("2027-Foo-01") == "", "unknown month name")
    check(dates.normalizeDate("2027-000000001-01") == "", "overlong numeric month rejected")
    check(dates.normalizeDate("9999-12-31") == "9999-12-31", "maximum date accepted")
    check(dates.normalizeDate("0001-1-1") == "0001-01-01", "minimum date accepted")
    check(dates.normalizeDate("2027-1-001") == "", "overlong day rejected")
    check(dates.normalizeDate(" 2027-1-2 ") == "2027-01-02", "outer whitespace trimmed")
    check(dates.remainingDays("2027-01-01", "2026-12-31") == Some(1), "year boundary")
    check(dates.remainingDays("2024-03-01", "2024-02-28") == Some(2), "leap date difference")
    check(dates.remainingDays("2026-03-01", "2026-02-28") == Some(1), "non-leap date difference")
    check(dates.remainingDays("invalid", "2026-12-25") == None, "invalid legacy data")
    check(dates.remainingDays("2026-12-25", "invalid") == None, "invalid reference date")
    check(dates.remainingDays("2026-12-31", "2027-01-01") == Some(-1), "negative year boundary")
    check(dates.remainingDays("2000-03-01", "2000-02-28") == Some(2), "400-year leap difference")
    check(dates.remainingDays("1900-03-01", "1900-02-28") == Some(1), "century non-leap difference")
    check(dates.statusForDate("2026-12-24", "2026-12-25") == "已过期", "expired yesterday")
    check(dates.statusForDate("2026-12-25", "2026-12-25") == "今天到期", "expires today")
    check(dates.statusForDate("2027-01-01", "2026-12-25") == "7 天后到期", "seven day boundary")
    check(dates.statusForDate("2027-01-02", "2026-12-25") == "状态良好", "eight day boundary")
    let picked = DateTime.of(year: 2027, month: Month.of(8), dayOfMonth: 31)
    check(dates.normalizeDate("${picked.year}-${picked.month.toInteger()}-${picked.dayOfMonth}") == "2027-08-31",
        "date picker stores numeric month")
    check(dates.statusForDate("bad", "2026-12-25") == "日期待核对", "invalid date status")
    check(dates.normalizeDate(dates.today()) == dates.today(), "system local date format")
    let rules = ItemRules()
    check(rules.validationMessage("  ", "感冒用药", "1 盒", "2027-01-01") != "", "blank name rejected")
    check(rules.validationMessage("药品", "感冒用药", "0 盒", "2027-01-01") != "", "zero quantity rejected")
    check(rules.validationMessage("药品", "感冒用药", "1 盒", "2027-01-01") == "", "valid item")
    check(rules.validationMessage("　", "感冒用药", "1 盒", "2027-01-01") != "", "fullwidth blank name rejected")
    check(rules.validationMessage("药品", "　", "1 盒", "2027-01-01") != "", "fullwidth blank category rejected")
    let invalidAmounts: Array<String> = ["", "0", "0.00 盒", "-1 盒", "+1 盒", ".5 瓶", "1. 盒", "1.2.3 盒", "盒1", "1 盒2", "1", "1　", "1e3 盒", "1/2 瓶"]
    for (amount in invalidAmounts) {
        check(rules.validationMessage("药品", "感冒用药", amount, "2027-01-01") != "", "invalid quantity: ${amount}")
    }
    let validAmounts: Array<String> = ["0.5 瓶", "1盒", "12 tablets", " 2 盒 ", "1　盒"]
    for (amount in validAmounts) {
        check(rules.validationMessage("药品", "感冒用药", amount, "2027-01-01") == "", "valid quantity: ${amount}")
    }
    check(rules.validationMessage("药品", "感冒用药", "1 盒", "2027-02-29") != "", "item rejects invalid date")
    println("Domain tests passed. Local date: ${dates.today()}")
    0
}
