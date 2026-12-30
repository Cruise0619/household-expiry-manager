package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.navigation.*

/// ViewLocator: the host passes a route, and this component renders the matching
/// page component. ArkUI has no runtime DataTemplate lookup, so the route -> view
/// mapping is explicit; page view models remain independent of these UI types.
@Component
public class ViewLocator {
    @Prop var route: String

    func build() {
        Column {
            if (route == MenuRoutes.overview) {
                OverviewPage()
            } else if (route == MenuRoutes.inventory) {
                InventoryPage()
            } else if (route == MenuRoutes.entry) {
                EntryPage()
            } else if (route == MenuRoutes.settings) {
                SettingsPage()
            } else if (route == ContentRoutes.profile) {
                ProfilePage()
            } else if (route == ContentRoutes.privacy) {
                PrivacyPage()
            } else if (route == ContentRoutes.disclaimer) {
                DisclaimerPage()
            } else if (route == ContentRoutes.about) {
                AboutPage()
            } else if (route == ContentRoutes.photoPicker) {
                PhotoPickerPage()
            } else if (route == ContentRoutes.systemAlbum) {
                SystemAlbumPage()
            }
        }.width(100.percent).height(100.percent)
    }
}
