package ohos_app_cangjie_entry.navigation

import ohos_app_cangjie_common_library.navigation.*

public class ContentNavigationService <: IContentNavigationService {
    private let host: INavigationHost
    private let registry: IViewModelRegistry

    public init(host: INavigationHost, registry: IViewModelRegistry) {
        this.host = host
        this.registry = registry
    }

    public func push(route: String, parameter: ViewModelParameter): Unit {
        if (let Some(viewModel) <- registry.resolve(route)) {
            viewModel.setParameter(parameter)
        }
        host.pushContent(route)
    }

    public func pop(): Unit {
        host.popContent()
    }

    public func canGoBack(): Bool {
        host.canGoBackContent()
    }
}
