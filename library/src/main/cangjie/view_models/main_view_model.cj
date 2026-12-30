package ohos_app_cangjie_common_library.view_models

import std.collection.ArrayList
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.navigation.*

/// Application shell state. The content stack is owned here so navigation
/// services can remain independent of concrete page view-model types.
@Observed
public class MainViewModel {
    @Publish public var rootRoute: String = RootRoutes.mainRoute
    @Publish public var menuRoute: String = MenuRoutes.overview
    @Publish public var menuIndex: Int32 = 0
    @Publish public var contentStack: Array<String> = []
    @Publish public var currentContentRoute: String = ""

    // Bound after the service graph is constructed to avoid a construction cycle.
    private var menuNavigation: ?IMenuNavigationService = None

    public func bindMenuNavigation(service: IMenuNavigationService): Unit {
        menuNavigation = service
    }

    public func requestMenu(index: Int32): Unit {
        let route = MenuRoutes.routeAt(index)
        if (route == menuRoute) { return }
        if (let Some(service) <- menuNavigation) {
            service.navigateTo(route, MenuSelectionParameter())
        } else {
            applyMenu(route)
        }
    }

    public func applyMenu(route: String): Unit {
        menuRoute = route
        menuIndex = MenuRoutes.indexOf(route)
    }

    public func applyPushContent(route: String): Unit {
        let next = ArrayList<String>()
        for (existing in contentStack) { next.add(existing) }
        next.add(route)
        contentStack = next.toArray()
        currentContentRoute = route
    }

    public func applyPopContent(): Bool {
        if (contentStack.size == 0) {
            currentContentRoute = ""
            return false
        }
        let next = ArrayList<String>()
        var index = 0
        while (index < contentStack.size - 1) {
            next.add(contentStack[index])
            index += 1
        }
        contentStack = next.toArray()
        currentContentRoute = if (contentStack.size > 0) { contentStack[contentStack.size - 1] } else { "" }
        true
    }

    public func applyClearContent(): Unit {
        contentStack = []
        currentContentRoute = ""
    }
}

extend MainViewModel <: INavigationHost {
    public func showRoot(route: String): Unit {
        rootRoute = route
    }

    public func showMenu(route: String): Unit {
        applyMenu(route)
    }

    public func pushContent(route: String): Unit {
        applyPushContent(route)
    }

    public func popContent(): Bool {
        applyPopContent()
    }

    public func clearContent(): Unit {
        applyClearContent()
    }

    public func canGoBackContent(): Bool {
        contentStack.size > 0
    }
}

extend MainViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {}
}
