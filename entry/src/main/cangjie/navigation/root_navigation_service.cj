package ohos_app_cangjie_entry.navigation

import ohos_app_cangjie_common_library.navigation.*

public class RootNavigationService <: IRootNavigationService {
    private let host: INavigationHost
    private let registry: IViewModelRegistry

    public init(host: INavigationHost, registry: IViewModelRegistry) {
        this.host = host
        this.registry = registry
    }

    public func showMain(): Unit {
        host.clearContent()
        host.showRoot(RootRoutes.mainRoute)
        if (let Some(viewModel) <- registry.resolve(MenuRoutes.overview)) {
            viewModel.setParameter(MenuSelectionParameter())
        }
        host.showMenu(MenuRoutes.overview)
    }
}
