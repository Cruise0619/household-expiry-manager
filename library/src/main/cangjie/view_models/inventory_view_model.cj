package ohos_app_cangjie_common_library.view_models

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.repositories.*
import ohos_app_cangjie_common_library.services.*

@Observed
public class InventoryViewModel {
    private var repository: IItemRepository
    private var expiration: IExpirationService
    private var searchService: ISearchService
    private var menuNavigation: IMenuNavigationService

    @Publish public var items: ObservedArrayList<HouseholdItem> = ObservedArrayList<HouseholdItem>()
    @Publish public var filteredCount: Int64 = 0
    @Publish public var selectedCategory: String = "全部"
    @Publish public var selectedStatus: String = "全部"
    @Publish public var searchText: String = ""
    @Publish public var pendingDeleteId: Int64 = -1
    @Publish public var isBusy: Bool = false
    @Publish public var storageMessage: String = ""
    @Publish public var inventoryMessage: String = ""

    public func refreshItems(): Unit {
        if (!repository.isAvailable()) {
            storageMessage = repository.lastError()
            return
        }
        let loaded = repository.listAll()
        if (repository.lastError() != "") {
            storageMessage = repository.lastError()
            return
        }
        storageMessage = ""
        items = ObservedArrayList<HouseholdItem>(loaded)
        if (pendingDeleteId >= 0) {
            var stillPresent = false
            for (item in loaded) {
                if (item.id == pendingDeleteId) { stillPresent = true }
            }
            if (!stillPresent) { pendingDeleteId = -1 }
        }
        refreshFilterCount()
    }

    public func matchesFilter(item: HouseholdItem): Bool {
        let keyword = searchText.trimAscii()
        let categoryMatches = selectedCategory == "全部" || selectedCategory == item.category
        let textMatches = keyword == "" || searchService.matches(item.name, keyword) ||
            searchService.matches(item.category, keyword)
        let today = expiration.today()
        let status = expiration.statusForDate(item.expiryDate, today)
        let statusMatches = selectedStatus == "全部" ||
            (selectedStatus == "需处理" && status != "状态良好") ||
            (selectedStatus == "正常" && status == "状态良好") ||
            (selectedStatus == "已过期" && status == "已过期")
        categoryMatches && textMatches && statusMatches
    }

    public func refreshFilterCount(): Unit {
        var count: Int64 = 0
        var index: Int64 = 0
        while (index < items.size) {
            if (matchesFilter(items[index])) { count += 1 }
            index += 1
        }
        filteredCount = count
    }

    public func chooseCategory(value: String): Unit {
        selectedCategory = value
        refreshFilterCount()
    }

    public func chooseStatus(value: String): Unit {
        selectedStatus = value
        refreshFilterCount()
    }

    public func search(value: String): Unit {
        searchText = value
        refreshFilterCount()
    }

    public func requestDelete(index: Int64): Unit {
        if (index >= 0 && index < items.size && !isBusy) {
            pendingDeleteId = items[index].id
        }
    }

    public func cancelDelete(): Unit { pendingDeleteId = -1 }

    public func confirmDelete(): Unit {
        if (pendingDeleteId < 0 || isBusy) { return }
        isBusy = true
        let id = pendingDeleteId
        if (repository.remove(id)) {
            pendingDeleteId = -1
            inventoryMessage = "药品已移除"
            refreshItems()
        } else {
            storageMessage = repository.lastError()
            inventoryMessage = "移除失败，药品仍保留在清单中"
        }
        isBusy = false
    }

    public func openNewEntry(): Unit {
        menuNavigation.navigateTo(MenuRoutes.entry, EntryParameter())
    }

    public func editItem(index: Int64): Unit {
        if (index < 0 || index >= items.size) { return }
        menuNavigation.navigateTo(MenuRoutes.entry, EntryParameter(itemId: items[index].id))
    }
}

extend InventoryViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {
        match (parameter) {
            case _: MenuSelectionParameter => refreshItems()
            case _ => ()
        }
    }
}
