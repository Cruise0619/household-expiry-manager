package ohos_app_cangjie_entry.repositories
import std.collection.ArrayList
import ohos_app_cangjie_entry.models.HouseholdItem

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
    let repository = UnavailableItemRepository("storage failure")
    check(!repository.isAvailable() && repository.lastError() == "storage failure", "initialization failure observable")
    check(!repository.insert(items[0]), "failed storage rejects inserts")
    check(!repository.update(items[0]), "failed storage rejects edits")
    check(!repository.remove(4), "failed storage rejects deletion")
    check(repository.listAll().isEmpty() && repository.lastError() == "storage failure", "read preserves unavailable error")
    0
}
