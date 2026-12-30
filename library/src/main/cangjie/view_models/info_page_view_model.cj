package ohos_app_cangjie_common_library.view_models

import ohos_app_cangjie_common_library.navigation.*

/// Back-navigation controller shared by the static privacy/disclaimer/about pages.
public class InfoPageViewModel <: ViewModelBase {
    private let contentNavigation: IContentNavigationService

    public init(contentNavigation: IContentNavigationService) {
        this.contentNavigation = contentNavigation
    }

    public func setParameter(parameter: ViewModelParameter): Unit {}

    public func goBack(): Unit {
        contentNavigation.pop()
    }
}
