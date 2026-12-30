package ohos_app_cangjie_entry.navigation

import std.collection.ArrayList
import ohos_app_cangjie_common_library.navigation.*

func check(condition: Bool, label: String): Unit {
    if (!condition) { throw Exception("FAILED: ${label}") }
    println("PASS ${label}")
}

class FakeHost <: INavigationHost {
    public let log: ArrayList<String>
    public var root: String = ""
    public var menu: String = ""
    public var stack: ArrayList<String> = ArrayList<String>()

    public init(log: ArrayList<String>) {
        this.log = log
    }

    public func showRoot(route: String): Unit {
        root = route
        log.add("root:${route}")
    }

    public func showMenu(route: String): Unit {
        menu = route
        log.add("menu:${route}")
    }

    public func pushContent(route: String): Unit {
        stack.add(route)
        log.add("push:${route}")
    }

    public func popContent(): Bool {
        log.add("pop")
        if (stack.size == 0) { return false }
        stack.remove(at: stack.size - 1)
        true
    }

    public func clearContent(): Unit {
        log.add("clear")
        stack = ArrayList<String>()
    }

    public func canGoBackContent(): Bool {
        stack.size > 0
    }
}

class FakeViewModel <: ViewModelBase {
    private let log: ArrayList<String>
    private let name: String
    public var lastParameter: ViewModelParameter = EmptyParameter()

    public init(name: String, log: ArrayList<String>) {
        this.name = name
        this.log = log
    }

    public func setParameter(parameter: ViewModelParameter): Unit {
        lastParameter = parameter
        log.add("param:${name}")
    }
}

main(): Int64 {
    let log = ArrayList<String>()
    let host = FakeHost(log)
    let registry = ViewModelRegistry()
    let entry = FakeViewModel("entry", log)
    let profile = FakeViewModel("profile", log)
    let overview = FakeViewModel("overview", log)
    registry.register(MenuRoutes.entry, entry)
    registry.register(MenuRoutes.overview, overview)
    registry.register(ContentRoutes.profile, profile)

    check(registry.resolve(MenuRoutes.entry).isSome(), "registry resolves a registered view model")
    check(registry.resolve("missing/route").isNone(), "registry returns none for an unknown route")

    let menuNavigation = MenuNavigationService(host, registry)
    menuNavigation.navigateTo(MenuRoutes.entry, EntryParameter(itemId: 7))
    check(log.size >= 2 && log[0] == "param:entry" && log[1] == "menu:${MenuRoutes.entry}",
        "menu navigation injects the parameter before switching")
    check(host.menu == MenuRoutes.entry, "menu navigation selects the target menu")
    var itemId: Int64 = -1
    match (entry.lastParameter) {
        case request: EntryParameter => itemId = request.itemId
        case _ => ()
    }
    check(itemId == 7, "menu navigation delivers the concrete parameter")

    let contentNavigation = ContentNavigationService(host, registry)
    log.clear()
    check(!contentNavigation.canGoBack(), "content navigation starts without a stack")
    contentNavigation.push(ContentRoutes.profile, EmptyParameter())
    check(log.size >= 2 && log[0] == "param:profile" && log[1] == "push:${ContentRoutes.profile}",
        "content navigation injects the parameter before push")
    check(host.stack.size == 1 && contentNavigation.canGoBack(), "content navigation updates the stack")
    contentNavigation.pop()
    check(host.stack.size == 0 && !contentNavigation.canGoBack(), "content navigation pops the stack")

    let rootLog = ArrayList<String>()
    let rootHost = FakeHost(rootLog)
    let rootRegistry = ViewModelRegistry()
    let rootOverview = FakeViewModel("overview", rootLog)
    rootRegistry.register(MenuRoutes.overview, rootOverview)
    rootHost.stack.add(ContentRoutes.profile)
    let rootNavigation = RootNavigationService(rootHost, rootRegistry)
    rootNavigation.showMain()
    check(rootLog.size >= 4 && rootLog[0] == "clear" && rootLog[1] == "root:${RootRoutes.mainRoute}",
        "root navigation clears content and sets the main root")
    check(rootLog[2] == "param:overview" && rootLog[3] == "menu:${MenuRoutes.overview}",
        "root navigation injects the home page after clearing content")
    check(rootHost.stack.size == 0, "root navigation clears the content stack")

    let defaultPicker = PhotoPickerParameter(onSelected: { uris: Array<String> => println("${uris.size}") })
    let avatarPicker = PhotoPickerParameter(
        onSelected: { uris: Array<String> => println("${uris.size}") }, singleSelect: true)
    check(!defaultPicker.singleSelect && avatarPicker.singleSelect,
        "photo picker parameter supports avatar single-select mode")

    let selectedAlbumUris = ArrayList<String>()
    let albumParameter = SystemAlbumParameter(onSelected: { uris: Array<String> =>
        for (uri in uris) {
            selectedAlbumUris.add(uri)
        }
    })
    albumParameter.onSelected(["file://media/Photo/1"])
    check(selectedAlbumUris.size == 1 && selectedAlbumUris[0] == "file://media/Photo/1",
        "system album parameter carries the selected photo")
    0
}
