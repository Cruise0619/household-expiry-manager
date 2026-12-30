package ohos_app_cangjie_common_library.view_models

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.repositories.*
import ohos_app_cangjie_common_library.services.*

@Observed
public class OverviewViewModel {
    private var repository: IItemRepository
    private var expiration: IExpirationService
    private var menuNavigation: IMenuNavigationService

    @Publish public var items: ObservedArrayList<HouseholdItem> = ObservedArrayList<HouseholdItem>()
    @Publish public var totalCount: Int64 = 0
    @Publish public var urgentCount: Int64 = 0
    @Publish public var safeCount: Int64 = 0
    @Publish public var expiredCount: Int64 = 0
    @Publish public var expiringCount: Int64 = 0
    @Publish public var invalidDateCount: Int64 = 0
    @Publish public var todayText: String = ""
    @Publish public var storageMessage: String = ""

    public func refreshItems(): Unit {
        let today = expiration.today()
        todayText = today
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
        totalCount = items.size
        safeCount = 0
        expiredCount = 0
        expiringCount = 0
        invalidDateCount = 0
        for (item in loaded) {
            if (let Some(days) <- expiration.remainingDays(item.expiryDate, today)) {
                if (days < 0) { expiredCount += 1 }
                else if (days <= 7) { expiringCount += 1 }
                else { safeCount += 1 }
            } else {
                invalidDateCount += 1
            }
        }
        urgentCount = expiredCount + expiringCount + invalidDateCount
    }

    public func openNewEntry(): Unit {
        menuNavigation.navigateTo(MenuRoutes.entry, EntryParameter())
    }

    public func editItem(itemId: Int64): Unit {
        menuNavigation.navigateTo(MenuRoutes.entry, EntryParameter(itemId: itemId))
    }
}

extend OverviewViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {
        match (parameter) {
            case _: MenuSelectionParameter => refreshItems()
            case _ => ()
        }
    }
}
