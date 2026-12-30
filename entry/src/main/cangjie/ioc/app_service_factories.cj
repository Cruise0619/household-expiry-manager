package ohos_app_cangjie_entry.ioc

import kit.AbilityKit.*
import ohos_app_cangjie_common_library.repositories.*
import ohos_app_cangjie_common_library.services.*

public func buildItemRepository(context: UIAbilityContext): IItemRepository {
    try {
        RdbItemRepository(context)
    } catch (_: Exception) {
        UnavailableItemRepository("本地存储无法打开，请重启应用后重试。原有数据未删除。")
    }
}

public func buildProfileStorage(context: UIAbilityContext): IProfileStorage {
    try {
        ProfileStore(context)
    } catch (_: Exception) {
        UnavailableProfileStorage()
    }
}

public func buildAvatarPicker(context: UIAbilityContext, profileStorage: IProfileStorage): IAvatarPickerService {
    AvatarPickerService(context, profileStorage)
}

public func buildMedicineCapture(context: UIAbilityContext): IMedicineCaptureService {
    MedicineCaptureService(context)
}

public func buildSystemAlbum(context: UIAbilityContext): ISystemAlbumService {
    SystemAlbumService(context)
}
