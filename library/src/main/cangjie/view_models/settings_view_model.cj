package ohos_app_cangjie_common_library.view_models

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.repositories.*

@Observed
public class SettingsViewModel {
    private var repository: IItemRepository
    private var contentNavigation: IContentNavigationService

    @Publish public var refreshMessage: String = ""

    public func refreshData(): Unit {
        if (!repository.isAvailable()) {
            refreshMessage = repository.lastError()
            return
        }
        let loaded = repository.listAll()
        if (repository.lastError() != "") {
            refreshMessage = repository.lastError()
            return
        }
        refreshMessage = "已刷新，共 ${loaded.size} 条记录"
    }

    public func openProfile(): Unit {
        refreshMessage = ""
        contentNavigation.push(ContentRoutes.profile, EmptyParameter())
    }

    public func openPrivacy(): Unit {
        refreshMessage = ""
        contentNavigation.push(ContentRoutes.privacy, EmptyParameter())
    }

    public func openDisclaimer(): Unit {
        refreshMessage = ""
        contentNavigation.push(ContentRoutes.disclaimer, EmptyParameter())
    }

    public func openAbout(): Unit {
        refreshMessage = ""
        contentNavigation.push(ContentRoutes.about, EmptyParameter())
    }

    public func openSettingsDetail(action: String): Unit {
        if (action == "profile") { openProfile() }
        else if (action == "privacy") { openPrivacy() }
        else if (action == "disclaimer") { openDisclaimer() }
        else if (action == "about") { openAbout() }
    }
}

extend SettingsViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {}
}
