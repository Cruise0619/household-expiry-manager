package ohos_app_cangjie_entry.repositories

import std.collection.ArrayList
import kit.AbilityKit.UIAbilityContext
import kit.ArkData.*
import kit.PerformanceAnalysisKit.Hilog
import ohos.business_exception.BusinessException
import ohos_app_cangjie_entry.models.*

public class RdbItemRepository <: IItemRepository {
    private let store: RdbStore

    public init(context: UIAbilityContext) {
        let rdb = getRdbStore(context,
            StoreConfig(RelationalStoreSecurityLevel.S4, name: "expiry_keeper.db"))
        store = rdb
        rdb.executeSql("CREATE TABLE IF NOT EXISTS household_items (" +
            "id INTEGER PRIMARY KEY, " +
            "name TEXT NOT NULL, " +
            "category TEXT NOT NULL, " +
            "quantity TEXT NOT NULL, " +
            "expiry_date TEXT NOT NULL, " +
            "status TEXT NOT NULL)")
        rdb.executeSql("CREATE TABLE IF NOT EXISTS app_meta (" +
            "meta_key TEXT PRIMARY KEY, " +
            "meta_value TEXT NOT NULL)")
        seedIfNeeded()
    }

    public func listAll(): ArrayList<HouseholdItem> {
        let result = ArrayList<HouseholdItem>()
        try {
            let resultSet = store.querySql(
                "SELECT id, name, category, quantity, expiry_date, status " +
                "FROM household_items ORDER BY expiry_date ASC, id ASC")
            try {
                let rowCount = resultSet.rowCount
                var row: Int32 = 0
                while (row < rowCount) {
                    resultSet.goToNextRow()
                    result.add(HouseholdItem(
                        resultSet.getLong(0),
                        resultSet.getString(1),
                        resultSet.getString(2),
                        resultSet.getString(3),
                        resultSet.getString(4),
                        resultSet.getString(5)))
                    row = row + 1
                }
            } finally {
                resultSet.close()
            }
        } catch (e: BusinessException) {
            Hilog.error(0, "ExpiryKeeper", "查询药品数据失败: ${e.message}")
        }
        result
    }

    public func insert(item: HouseholdItem): Bool {
        try {
            store.executeSql(
                "INSERT INTO household_items " +
                "(id, name, category, quantity, expiry_date, status) VALUES (?, ?, ?, ?, ?, ?)",
                bindArgs: [
                    RelationalStoreValueType.Integer(item.id),
                    RelationalStoreValueType.StringValue(item.name),
                    RelationalStoreValueType.StringValue(item.category),
                    RelationalStoreValueType.StringValue(item.quantity),
                    RelationalStoreValueType.StringValue(item.expiryDate),
                    RelationalStoreValueType.StringValue(item.status)
                ])
            return true
        } catch (e: BusinessException) {
            Hilog.error(0, "ExpiryKeeper", "保存药品数据失败: ${e.message}")
            return false
        }
    }

    public func remove(id: Int64): Bool {
        try {
            store.executeSql("DELETE FROM household_items WHERE id = ?",
                bindArgs: [RelationalStoreValueType.Integer(id)])
            return true
        } catch (e: BusinessException) {
            Hilog.error(0, "ExpiryKeeper", "删除药品数据失败: ${e.message}")
            return false
        }
    }

    private func seedIfNeeded(): Unit {
        var seeded = false
        try {
            let resultSet = store.querySql(
                "SELECT meta_key FROM app_meta WHERE meta_key = ?",
                bindArgs: [RelationalStoreValueType.StringValue("seed_v1")])
            try {
                seeded = resultSet.rowCount > 0
            } finally {
                resultSet.close()
            }
        } catch (e: BusinessException) {
            seeded = false
        }
        if (seeded) { return }

        try {
            store.beginTransaction()
            insertSeed(1, "儿童退烧药", "退烧止痛", "1 盒", "2026-10-18", "已过期")
            insertSeed(2, "复方感冒灵", "感冒用药", "2 盒", "2026-10-25", "3 天后到期")
            insertSeed(3, "碘伏消毒液", "外用药", "1 瓶", "2026-11-12", "21 天后到期")
            insertSeed(4, "医用创可贴", "医疗用品", "12 片", "2027-06-30", "状态良好")
            store.executeSql(
                "INSERT INTO app_meta (meta_key, meta_value) VALUES (?, ?)",
                bindArgs: [
                    RelationalStoreValueType.StringValue("seed_v1"),
                    RelationalStoreValueType.StringValue("1")
                ])
            store.commit()
        } catch (e: BusinessException) {
            store.rollBack()
            throw e
        }
    }

    private func insertSeed(id: Int64, name: String, category: String, quantity: String,
        expiryDate: String, status: String): Unit {
        store.executeSql(
            "INSERT INTO household_items " +
            "(id, name, category, quantity, expiry_date, status) VALUES (?, ?, ?, ?, ?, ?)",
            bindArgs: [
                RelationalStoreValueType.Integer(id),
                RelationalStoreValueType.StringValue(name),
                RelationalStoreValueType.StringValue(category),
                RelationalStoreValueType.StringValue(quantity),
                RelationalStoreValueType.StringValue(expiryDate),
                RelationalStoreValueType.StringValue(status)
            ])
    }
}
