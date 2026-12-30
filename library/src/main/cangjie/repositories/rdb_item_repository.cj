package ohos_app_cangjie_common_library.repositories

import std.collection.ArrayList
import std.collection.HashMap
import kit.AbilityKit.UIAbilityContext
import kit.ArkData.*
import kit.PerformanceAnalysisKit.Hilog

import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.services.*

public class RdbItemRepository <: IItemRepository {
    private let store: RdbStore
    private var errorMessage: String = ""
    public func lastError(): String { errorMessage }
    public func isAvailable(): Bool { true }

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

        // Inspect the schema so upgrading an existing installation retains all records.
        let columns = rdb.querySql("PRAGMA table_info(household_items)")
        var hasProductionDate = false
        try {
            var row: Int32 = 0
            while (row < columns.rowCount) {
                columns.goToNextRow()
                if (columns.getString(1) == "production_date") { hasProductionDate = true }
                row += 1
            }
        } finally { columns.close() }
        if (!hasProductionDate) {
            rdb.executeSql("ALTER TABLE household_items ADD COLUMN production_date TEXT NOT NULL DEFAULT ''")
        }
    }

    public func listAll(): ArrayList<HouseholdItem> {
        errorMessage = ""
        let result = ArrayList<HouseholdItem>()
        try {
            let resultSet = store.querySql(
                "SELECT id, name, category, quantity, expiry_date, status, production_date " +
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
                        resultSet.getString(5), productionDate: resultSet.getString(6)))
                    row = row + 1
                }
            } finally {
                resultSet.close()
            }
        } catch (e: Exception) {
            errorMessage = "读取失败，请重试；当前列表可能不完整"
            Hilog.error(0, "ExpiryKeeper", "查询药品数据失败: ${e.message}")
        }
        orderedItems(result)
    }

    public func insert(item: HouseholdItem): Bool {
        if (!validate(item)) { return false }
        try {
            store.executeSql(
                "INSERT INTO household_items " +
                "(id, name, category, quantity, expiry_date, status, production_date) VALUES (?, ?, ?, ?, ?, ?, ?)",
                bindArgs: [
                    RelationalStoreValueType.Integer(item.id),
                    RelationalStoreValueType.StringValue(item.name.trimAscii()),
                    RelationalStoreValueType.StringValue(item.category.trimAscii()),
                    RelationalStoreValueType.StringValue(item.quantity.trimAscii()),
                    RelationalStoreValueType.StringValue(ExpirationService().normalizeDate(item.expiryDate)),
                    RelationalStoreValueType.StringValue(ExpirationService().statusForDate(item.expiryDate, ExpirationService().today())),
                    RelationalStoreValueType.StringValue(ExpirationService().normalizeDate(item.productionDate))
                ])
            return true
        } catch (e: Exception) {
            errorMessage = "保存失败，数据未写入，请重试"
            Hilog.error(0, "ExpiryKeeper", "保存药品数据失败: ${e.message}")
            return false
        }
    }

    public func remove(id: Int64): Bool {
        errorMessage = ""
        try {
            let changed = store.delete(RdbPredicates("household_items").equalTo("id", RelationalStoreValueType.Integer(id)))
            if (changed != 1) {
                errorMessage = "药品记录已不存在，请刷新列表"
                return false
            }
            return true
        } catch (e: Exception) {
            errorMessage = "删除失败，请重试"
            Hilog.error(0, "ExpiryKeeper", "删除药品数据失败: ${e.message}")
            return false
        }
    }

    private func validate(item: HouseholdItem): Bool {
        errorMessage = ItemRules().validationMessage(item.name, item.category, item.quantity, item.expiryDate, productionDate: item.productionDate)
        errorMessage.isEmpty()
    }

    public func update(item: HouseholdItem): Bool {
        if (!validate(item)) { return false }
        try {
            let values = HashMap<String, RelationalStoreValueType>()
            values.add("name", RelationalStoreValueType.StringValue(item.name.trimAscii()))
            values.add("category", RelationalStoreValueType.StringValue(item.category.trimAscii()))
            values.add("quantity", RelationalStoreValueType.StringValue(item.quantity.trimAscii()))
            values.add("production_date", RelationalStoreValueType.StringValue(ExpirationService().normalizeDate(item.productionDate)))
            values.add("expiry_date", RelationalStoreValueType.StringValue(ExpirationService().normalizeDate(item.expiryDate)))
            values.add("status", RelationalStoreValueType.StringValue(ExpirationService().statusForDate(item.expiryDate, ExpirationService().today())))
            let changed = store.update(values, RdbPredicates("household_items").equalTo("id", RelationalStoreValueType.Integer(item.id)))
            if (changed != 1) {
                errorMessage = "药品记录已不存在，请刷新列表"
                return false
            }
            true
        } catch (e: Exception) {
            errorMessage = "修改失败，原数据未改变，请重试"
            Hilog.error(0, "ExpiryKeeper", "修改药品失败: ${e.message}")
            false
        }
    }
}



