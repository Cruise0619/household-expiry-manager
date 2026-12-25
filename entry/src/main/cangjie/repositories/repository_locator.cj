package ohos_app_cangjie_entry.repositories

import kit.AbilityKit.UIAbilityContext
import kit.PerformanceAnalysisKit.Hilog

private var appItemRepository: IItemRepository = UnavailableItemRepository("数据库尚未初始化")

public func currentItemRepository(): IItemRepository { appItemRepository }

public func initializeItemRepository(context: UIAbilityContext): Unit {
    try {
        appItemRepository = RdbItemRepository(context)
    } catch (e: Exception) {
        appItemRepository = UnavailableItemRepository("本地存储无法打开，请重启应用后重试。原有数据未删除。")
        Hilog.error(0, "ExpiryKeeper", "数据库初始化失败: ${e.message}")
    }
}
