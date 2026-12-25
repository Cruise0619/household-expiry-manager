package ohos_app_cangjie_entry.repositories

import std.collection.ArrayList
import ohos_app_cangjie_entry.models.*

public interface IItemRepository {
    func listAll(): ArrayList<HouseholdItem>
    func insert(item: HouseholdItem): Bool
    func remove(id: Int64): Bool
}

public class SampleItemRepository <: IItemRepository {
    private let items: ArrayList<HouseholdItem> = ArrayList<HouseholdItem>([
        HouseholdItem(1, "儿童退烧药", "退烧止痛", "1 盒", "2026-10-18", "已过期"),
        HouseholdItem(2, "复方感冒灵", "感冒用药", "2 盒", "2026-10-25", "3 天后到期"),
        HouseholdItem(3, "碘伏消毒液", "外用药", "1 瓶", "2026-11-12", "21 天后到期"),
        HouseholdItem(4, "医用创可贴", "医疗用品", "12 片", "2027-06-30", "状态良好")
    ])

    public func listAll(): ArrayList<HouseholdItem> {
        let snapshot = ArrayList<HouseholdItem>()
        for (item in items) { snapshot.add(item) }
        snapshot
    }

    public func insert(item: HouseholdItem): Bool {
        items.add(item)
        true
    }

    public func remove(id: Int64): Bool {
        var index: Int64 = 0
        while (index < items.size) {
            if (items[index].id == id) {
                items.remove(at: index)
                return true
            }
            index = index + 1
        }
        false
    }
}
