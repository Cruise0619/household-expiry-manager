package ohos_app_cangjie_entry.ioc

import kit.AbilityKit.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.repositories.*
import ohos_app_cangjie_common_library.services.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.navigation.*

/// Typed, reflection-free IoC assembly. MainAbility registers adapters; build()
/// constructs the object graph and injects interface dependencies through the
/// generated constructors of the @Observed view models.
public class ServiceCollection {
    private var itemRepositoryFactory: (UIAbilityContext) -> IItemRepository = {
        context: UIAbilityContext => buildItemRepository(context)
    }
    private var expirationFactory: () -> IExpirationService = {
        => ExpirationService()
    }
    private var validationFactory: () -> IItemValidationService = {
        => ItemValidationService()
    }
    private var searchFactory: () -> ISearchService = {
        => SearchService()
    }
    private var categoryFactory: () -> ICategoryService = {
        => CategoryService()
    }
    private var profileStorageFactory: (UIAbilityContext) -> IProfileStorage = {
        context: UIAbilityContext => buildProfileStorage(context)
    }
    private var avatarPickerFactory: (UIAbilityContext, IProfileStorage) -> IAvatarPickerService = {
        context: UIAbilityContext, profile: IProfileStorage => buildAvatarPicker(context, profile)
    }
    private var medicineCaptureFactory: (UIAbilityContext) -> IMedicineCaptureService = {
        context: UIAbilityContext => buildMedicineCapture(context)
    }
    private var systemAlbumFactory: (UIAbilityContext) -> ISystemAlbumService = {
        context: UIAbilityContext => buildSystemAlbum(context)
    }

    public func addItemRepository(factory: (UIAbilityContext) -> IItemRepository): ServiceCollection {
        this.itemRepositoryFactory = factory
        this
    }

    public func addProfileStorage(factory: (UIAbilityContext) -> IProfileStorage): ServiceCollection {
        this.profileStorageFactory = factory
        this
    }

    public func addAvatarPicker(factory: (UIAbilityContext, IProfileStorage) -> IAvatarPickerService): ServiceCollection {
        this.avatarPickerFactory = factory
        this
    }

    public func addMedicineCapture(factory: (UIAbilityContext) -> IMedicineCaptureService): ServiceCollection {
        this.medicineCaptureFactory = factory
        this
    }

    public func addSystemAlbum(factory: (UIAbilityContext) -> ISystemAlbumService): ServiceCollection {
        this.systemAlbumFactory = factory
        this
    }

    public func build(context: UIAbilityContext): ServiceLocator {
        let repository = itemRepositoryFactory(context)
        let expiration = expirationFactory()
        let validation = validationFactory()
        let search = searchFactory()
        let category = categoryFactory()
        let profileStorage = profileStorageFactory(context)
        let avatarPicker = avatarPickerFactory(context, profileStorage)
        let medicineCapture = medicineCaptureFactory(context)
        let systemAlbum = systemAlbumFactory(context)

        let registry = ViewModelRegistry()
        let mainViewModel = MainViewModel()
        let rootNavigation = RootNavigationService(mainViewModel, registry)
        let menuNavigation = MenuNavigationService(mainViewModel, registry)
        let contentNavigation = ContentNavigationService(mainViewModel, registry)
        mainViewModel.bindMenuNavigation(menuNavigation)

        let overview = OverviewViewModel(repository: repository, expiration: expiration,
            menuNavigation: menuNavigation)
        let inventory = InventoryViewModel(repository: repository, expiration: expiration,
            searchService: search, menuNavigation: menuNavigation)
        let entry = EntryViewModel(repository: repository, expiration: expiration,
            validationService: validation, categoryService: category,
            captureService: medicineCapture, menuNavigation: menuNavigation,
            contentNavigation: contentNavigation)
        let photoPicker = PhotoPickerViewModel(captureService: medicineCapture,
            contentNavigation: contentNavigation)
        let settings = SettingsViewModel(repository: repository, contentNavigation: contentNavigation)
        let profile = ProfileViewModel(profileStorage: profileStorage, avatarPicker: avatarPicker,
            contentNavigation: contentNavigation)
        let systemAlbumViewModel = SystemAlbumViewModel(systemAlbum: systemAlbum,
            contentNavigation: contentNavigation)
        let infoPages = InfoPageViewModel(contentNavigation)

        registry.register(MenuRoutes.overview, overview)
        registry.register(MenuRoutes.inventory, inventory)
        registry.register(MenuRoutes.entry, entry)
        registry.register(MenuRoutes.settings, settings)
        registry.register(ContentRoutes.profile, profile)
        registry.register(ContentRoutes.privacy, infoPages)
        registry.register(ContentRoutes.disclaimer, infoPages)
        registry.register(ContentRoutes.about, infoPages)
        registry.register(ContentRoutes.photoPicker, photoPicker)
        registry.register(ContentRoutes.systemAlbum, systemAlbumViewModel)

        profile.loadProfile()
        entry.startNewItem()
        inventory.refreshItems()
        rootNavigation.showMain()

        ServiceLocator(
            rootNavigationService: rootNavigation,
            menuNavigationService: menuNavigation,
            contentNavigationService: contentNavigation,
            mainViewModel: mainViewModel,
            overviewViewModel: overview,
            inventoryViewModel: inventory,
            entryViewModel: entry,
            photoPickerViewModel: photoPicker,
            settingsViewModel: settings,
            profileViewModel: profile,
            systemAlbumViewModel: systemAlbumViewModel,
            infoPageViewModel: infoPages
        )
    }
}
