package ohos_app_cangjie_common_library.navigation

public interface ViewModelBase {
    func setParameter(parameter: ViewModelParameter): Unit
}

/// Base type for navigation parameters. Concrete parameter types carry only
/// page data; view models decide how to interpret them.
public interface ViewModelParameter {}

public class EmptyParameter <: ViewModelParameter {
    public init() {}
}

public class MenuSelectionParameter <: ViewModelParameter {
    public init() {}
}

public class EntryParameter <: ViewModelParameter {
    public let itemId: Int64
    public init(itemId!: Int64 = -1) {
        this.itemId = itemId
    }
}

public class PhotoPickerParameter <: ViewModelParameter {
    public let onSelected: (Array<String>) -> Unit
    public let singleSelect: Bool
    public init(onSelected!: (Array<String>) -> Unit, singleSelect!: Bool = false) {
        this.onSelected = onSelected
        this.singleSelect = singleSelect
    }
}

public class SystemAlbumParameter <: ViewModelParameter {
    public let onSelected: (Array<String>) -> Unit
    public init(onSelected!: (Array<String>) -> Unit) {
        this.onSelected = onSelected
    }
}

public class RootRoutes {
    public static let mainRoute: String = "root/main"
}

public class MenuRoutes {
    public static let overview: String = "menu/overview"
    public static let inventory: String = "menu/inventory"
    public static let entry: String = "menu/entry"
    public static let settings: String = "menu/settings"

    public static func routeAt(index: Int32): String {
        if (index == 0) { return MenuRoutes.overview }
        if (index == 1) { return MenuRoutes.inventory }
        if (index == 2) { return MenuRoutes.entry }
        MenuRoutes.settings
    }

    public static func indexOf(route: String): Int32 {
        if (route == MenuRoutes.overview) { return 0 }
        if (route == MenuRoutes.inventory) { return 1 }
        if (route == MenuRoutes.entry) { return 2 }
        3
    }
}

public class ContentRoutes {
    public static let profile: String = "content/profile"
    public static let privacy: String = "content/privacy"
    public static let disclaimer: String = "content/disclaimer"
    public static let about: String = "content/about"
    public static let photoPicker: String = "content/photoPicker"
    public static let systemAlbum: String = "content/systemAlbum"
}

/// Implemented by the shell view model. Navigation services call this interface
/// before switching so that page view models stay independent of stack layout.
public interface INavigationHost {
    func showRoot(route: String): Unit
    func showMenu(route: String): Unit
    func pushContent(route: String): Unit
    func popContent(): Bool
    func clearContent(): Unit
    func canGoBackContent(): Bool
}

public interface IViewModelRegistry {
    func register(route: String, viewModel: ViewModelBase): Unit
    func resolve(route: String): ?ViewModelBase
}

public interface IRootNavigationService {
    func showMain(): Unit
}

public interface IMenuNavigationService {
    func navigateTo(route: String, parameter: ViewModelParameter): Unit
}

public interface IContentNavigationService {
    func push(route: String, parameter: ViewModelParameter): Unit
    func pop(): Unit
    func canGoBack(): Bool
}
