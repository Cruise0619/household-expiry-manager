package ohos_app_cangjie_entry.ioc

import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.view_models.*

/// Global access point for the hand-wired application graph.
public class ServiceLocator {
    public static prop instance: ServiceLocator {
        get() {
            _instance ?? throw Exception("ServiceLocator has not been initialized")
        }
    }

    private static var _instance: ?ServiceLocator = None

    public static func initialize(value: ServiceLocator): Unit {
        _instance = value
    }

    public let rootNavigationService: IRootNavigationService
    public let menuNavigationService: IMenuNavigationService
    public let contentNavigationService: IContentNavigationService
    public let mainViewModel: MainViewModel
    public let overviewViewModel: OverviewViewModel
    public let inventoryViewModel: InventoryViewModel
    public let entryViewModel: EntryViewModel
    public let photoPickerViewModel: PhotoPickerViewModel
    public let settingsViewModel: SettingsViewModel
    public let profileViewModel: ProfileViewModel
    public let systemAlbumViewModel: SystemAlbumViewModel
    public let infoPageViewModel: InfoPageViewModel

    public init(
        rootNavigationService!: IRootNavigationService,
        menuNavigationService!: IMenuNavigationService,
        contentNavigationService!: IContentNavigationService,
        mainViewModel!: MainViewModel,
        overviewViewModel!: OverviewViewModel,
        inventoryViewModel!: InventoryViewModel,
        entryViewModel!: EntryViewModel,
        photoPickerViewModel!: PhotoPickerViewModel,
        settingsViewModel!: SettingsViewModel,
        profileViewModel!: ProfileViewModel,
        systemAlbumViewModel!: SystemAlbumViewModel,
        infoPageViewModel!: InfoPageViewModel
    ) {
        this.rootNavigationService = rootNavigationService
        this.menuNavigationService = menuNavigationService
        this.contentNavigationService = contentNavigationService
        this.mainViewModel = mainViewModel
        this.overviewViewModel = overviewViewModel
        this.inventoryViewModel = inventoryViewModel
        this.entryViewModel = entryViewModel
        this.photoPickerViewModel = photoPickerViewModel
        this.settingsViewModel = settingsViewModel
        this.profileViewModel = profileViewModel
        this.systemAlbumViewModel = systemAlbumViewModel
        this.infoPageViewModel = infoPageViewModel
    }
}
