package ohos_app_cangjie_entry

import kit.AbilityKit.*
import kit.PerformanceAnalysisKit.Hilog
import ohos.window.WindowStage
import ohos_app_cangjie_common_library.*
import ohos_app_cangjie_common_library.services.*
import ohos_app_cangjie_entry.ioc.*

public class MainAbility <: UIAbility {
    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        Hilog.info(1, "ExpiryKeeper", "MainAbility created, business library ${libraryVersion()}")
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        let collection = ServiceCollection()
            .addItemRepository({ context: UIAbilityContext => buildItemRepository(context) })
            .addProfileStorage({ context: UIAbilityContext => buildProfileStorage(context) })
            .addAvatarPicker({ context: UIAbilityContext, profile: IProfileStorage =>
                buildAvatarPicker(context, profile)
            })
            .addMedicineCapture({ context: UIAbilityContext => buildMedicineCapture(context) })
            .addSystemAlbum({ context: UIAbilityContext => buildSystemAlbum(context) })
        ServiceLocator.initialize(collection.build(this.context))
        windowStage.loadContent("EntryView")
    }
}
