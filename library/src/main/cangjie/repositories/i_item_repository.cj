package ohos_app_cangjie_common_library.repositories

import std.collection.ArrayList
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.services.ExpirationService

public interface IItemRepository {
    func listAll(): ArrayList<HouseholdItem>
    func insert(item: HouseholdItem): Bool
    func update(item: HouseholdItem): Bool
    func remove(id: Int64): Bool
    func lastError(): String
    func isAvailable(): Bool
}

// Initialization errors must never turn into apparently persistent in-memory writes.
public class UnavailableItemRepository <: IItemRepository {
    private let reason: String
    public init(reason: String) { this.reason = reason }
    public func listAll(): ArrayList<HouseholdItem> { ArrayList<HouseholdItem>() }
    public func insert(item: HouseholdItem): Bool { false }
    public func update(item: HouseholdItem): Bool { false }
    public func remove(id: Int64): Bool { false }
    public func lastError(): String { reason }
    public func isAvailable(): Bool { false }
}

public func normalizedItem(item: HouseholdItem, today: String): HouseholdItem {
    let dates = ExpirationService()
    let normalized = dates.normalizeDate(item.expiryDate)
    HouseholdItem(item.id, item.name, item.category, item.quantity,
        if (normalized.isEmpty()) { item.expiryDate } else { normalized },
        dates.statusForDate(item.expiryDate, today), productionDate: item.productionDate)
}

public func orderedItems(items: ArrayList<HouseholdItem>): ArrayList<HouseholdItem> {
    let output = ArrayList<HouseholdItem>()
    let dates = ExpirationService()
    let today = dates.today()
    for (item in items) { output.add(normalizedItem(item, today)) }
    // Invalid legacy dates remain visible at the top so they can be corrected.
    var index: Int64 = 1
    while (index < output.size) {
        var cursor = index
        while (cursor > 0) {
            let left = dates.normalizeDate(output[cursor - 1].expiryDate)
            let right = dates.normalizeDate(output[cursor].expiryDate)
            if (left < right || (left == right && output[cursor - 1].id <= output[cursor].id)) { break }
            let swap = output[cursor - 1]
            output[cursor - 1] = output[cursor]
            output[cursor] = swap
            cursor -= 1
        }
        index += 1
    }
    output
}
