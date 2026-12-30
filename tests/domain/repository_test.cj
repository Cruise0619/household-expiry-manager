package ohos_app_cangjie_common_library.repositories
import std.collection.ArrayList
import ohos_app_cangjie_common_library.models.HouseholdItem

func check(condition: Bool, label: String): Unit {
    if (!condition) { throw Exception("FAILED: ${label}") }
    println("PASS ${label}")
}

main(): Int64 {
    let items = ArrayList<HouseholdItem>([
        HouseholdItem(4, "late", "其他", "1 盒", "2027-12-01", "旧状态"),
        HouseholdItem(3, "early", "其他", "1 盒", "2027-2-1", "旧状态"),
        HouseholdItem(2, "same", "其他", "1 盒", "2027-02-01", "旧状态"),
        HouseholdItem(1, "invalid", "其他", "1 盒", "bad", "状态良好")
    ])
    let result = orderedItems(items)
    check(result.size == 4, "preserve all records")
    check(result[0].id == 1 && result[0].status == "日期待核对", "invalid legacy date visible first")
    check(result[1].id == 2 && result[2].id == 3 && result[3].id == 4, "normalized date and id sorting")
    check(result[2].expiryDate == "2027-02-01", "legacy date normalized")
    check(result[1].status != "旧状态", "stored status ignored")
    check(items[0].id == 4, "input snapshot unmodified")
    check(orderedItems(ArrayList<HouseholdItem>()).isEmpty(), "empty repository ordering")
    let legacy = ArrayList<HouseholdItem>([
        HouseholdItem(8, "english", "其他", "1 盒", "2027-December-1", "旧状态"),
        HouseholdItem(7, "numeric", "其他", "1 盒", "2027-12-01", "旧状态"),
        HouseholdItem(6, "broken", "其他", "1 盒", "", "状态良好"),
        HouseholdItem(5, "broken", "其他", "1 盒", "bad", "状态良好")
    ])
    let legacyResult = orderedItems(legacy)
    check(legacyResult[0].id == 5 && legacyResult[1].id == 6, "invalid dates ordered by id")
    check(legacyResult[2].id == 7 && legacyResult[3].id == 8, "English legacy dates ordered canonically")
    check(legacyResult[3].expiryDate == "2027-12-01", "English legacy date normalized")
    check(legacy[0].expiryDate == "2027-December-1" && legacy[0].status == "旧状态", "normalization preserves input fields")
    check(normalizedItem(items[0], "2027-12-01").status == "今天到期", "status derives from supplied current day")
    let repository = UnavailableItemRepository("storage failure")
    check(!repository.isAvailable() && repository.lastError() == "storage failure", "initialization failure observable")
    check(!repository.insert(items[0]), "failed storage rejects inserts")
    check(!repository.update(items[0]), "failed storage rejects edits")
    check(!repository.remove(4), "failed storage rejects deletion")
    check(repository.listAll().isEmpty() && repository.lastError() == "storage failure", "read preserves unavailable error")
    0
}
