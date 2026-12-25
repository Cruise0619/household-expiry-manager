package ohos_app_cangjie_entry

import kit.AbilityKit.*
import kit.PerformanceAnalysisKit.Hilog
import ohos.window.WindowStage
import ohos_app_cangjie_entry.repositories.*
import ohos_app_cangjie_entry.services.initializeAvatarPicker
import ohos_app_cangjie_entry.services.initializeMedicineCapture
import ohos_app_cangjie_entry.services.initializeProfileStore

public class MainAbility <: UIAbility {
    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        Hilog.info(1, "ExpiryKeeper", "MainAbility created")
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        initializeItemRepository(this.context)
        initializeProfileStore(this.context)
        initializeAvatarPicker(this.context)
        initializeMedicineCapture(this.context)
        windowStage.loadContent("EntryView")
    }
}
