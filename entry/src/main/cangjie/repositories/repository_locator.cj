package ohos_app_cangjie_entry.repositories

import kit.AbilityKit.UIAbilityContext
import kit.PerformanceAnalysisKit.Hilog
import ohos.business_exception.BusinessException

private var appItemRepository: IItemRepository = SampleItemRepository()

public func currentItemRepository(): IItemRepository {
    appItemRepository
}

public func initializeItemRepository(context: UIAbilityContext): Unit {
    try {
        appItemRepository = RdbItemRepository(context)
    } catch (e: BusinessException) {
        appItemRepository = SampleItemRepository()
        Hilog.error(0, "ExpiryKeeper", "数据库初始化失败，已回退到内存仓库: ${e.message}")
    }
}
