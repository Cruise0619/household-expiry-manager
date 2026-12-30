package ohos_app_cangjie_common_library.services

import std.time.DateTime
import std.time.Month

public interface IExpirationService {
    func today(): String
    func normalizeDate(value: String): String
    func remainingDays(expiryDate: String, today: String): ?Int64
    func statusForDate(expiryDate: String, today: String): String
    func dateTimeFor(value: String): DateTime
    func statusLabel(remainingDays: Int64): String
}

public class ExpirationService <: IExpirationService {
    public func today(): String {
        let now = DateTime.now()
        "${now.year}-${pad(now.month.toInteger())}-${pad(now.dayOfMonth)}"
    }

    private func pad(value: Int64): String {
        if (value < 10) { "0${value}" } else { "${value}" }
    }

    private func number(value: String): Int64 {
        if (value.isEmpty()) { return -1 }
        var result: Int64 = 0
        for (byte in value.toArray()) {
            if (byte < 48 || byte > 57) { return -1 }
            result = result * 10 + Int64(byte - 48)
        }
        result
    }

    // Older builds formatted the picker's Month enum directly, producing values
    // such as "2035-December-27". Accept those legacy values and normalize them
    // to the canonical numeric form instead of treating them as corrupt data.
    private func monthNumber(value: String): Int64 {
        let token = value.trimAscii().toAsciiLower()
        let names: Array<String> = [
            "january", "february", "march", "april", "may", "june",
            "july", "august", "september", "october", "november", "december"
        ]
        let shortNames: Array<String> = [
            "jan", "feb", "mar", "apr", "may", "jun",
            "jul", "aug", "sep", "oct", "nov", "dec"
        ]
        var index: Int64 = 1
        while (index <= 12) {
            if (token == names[index - 1] || token == shortNames[index - 1] || (index == 9 && token == "sept")) {
                return index
            }
            index += 1
        }
        if (value.size > 2) { return -1 }
        number(value)
    }

    public func normalizeDate(value: String): String {
        let parts = value.trimAscii().split("-")
        if (parts.size != 3) { return "" }
        if (parts[0].size != 4 || parts[1].isEmpty() || parts[1].size > 9 ||
            parts[2].size < 1 || parts[2].size > 2) { return "" }
        let year = number(parts[0])
        let month = monthNumber(parts[1])
        let day = number(parts[2])
        if (year < 1 || year > 9999 || month < 1 || month > 12) { return "" }
        var limit: Int64 = 31
        if (month == 4 || month == 6 || month == 9 || month == 11) { limit = 30 }
        if (month == 2) {
            limit = if (year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)) { 29 } else { 28 }
        }
        if (day < 1 || day > limit) { return "" }
        "${parts[0]}-${pad(month)}-${pad(day)}"
    }

    // Gregorian civil-day arithmetic avoids DST-dependent 23/25-hour day differences.
    private func ordinal(normalized: String): Int64 {
        let parts = normalized.split("-")
        let year = number(parts[0])
        let month = number(parts[1])
        let day = number(parts[2])
        let previous = year - 1
        var result = 365 * previous + previous / 4 - previous / 100 + previous / 400 + day
        let lengths: Array<Int64> = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        var index: Int64 = 1
        while (index < month) {
            result += lengths[index - 1]
            index += 1
        }
        if (month > 2 && (year % 400 == 0 || (year % 4 == 0 && year % 100 != 0))) { result += 1 }
        result
    }

    public func remainingDays(expiryDate: String, today: String): ?Int64 {
        let expiry = normalizeDate(expiryDate)
        let current = normalizeDate(today)
        if (expiry.isEmpty() || current.isEmpty()) { return None }
        Some(ordinal(expiry) - ordinal(current))
    }

    public func statusForDate(expiryDate: String, today: String): String {
        if (let Some(days) <- remainingDays(expiryDate, today)) { return statusLabel(days) }
        "日期待核对"
    }

    public func dateTimeFor(value: String): DateTime {
        let normalized = normalizeDate(value)
        if (normalized.isEmpty()) { return DateTime.now() }
        let parts = normalized.split("-")
        DateTime.of(year: number(parts[0]), month: Month.of(number(parts[1])),
            dayOfMonth: number(parts[2]))
    }

    public func statusLabel(remainingDays: Int64): String {
        if (remainingDays < 0) { "已过期" }
        else if (remainingDays == 0) { "今天到期" }
        else if (remainingDays <= 7) { "${remainingDays} 天后到期" }
        else { "状态良好" }
    }
}
