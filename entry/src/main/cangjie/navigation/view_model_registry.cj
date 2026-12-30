package ohos_app_cangjie_entry.navigation

import std.collection.HashMap
import ohos_app_cangjie_common_library.navigation.*

public class ViewModelRegistry <: IViewModelRegistry {
    private let viewModels: HashMap<String, ViewModelBase> = HashMap<String, ViewModelBase>()

    public func register(route: String, viewModel: ViewModelBase): Unit {
        viewModels.add(route, viewModel)
    }

    public func resolve(route: String): ?ViewModelBase {
        viewModels.get(route)
    }
}
