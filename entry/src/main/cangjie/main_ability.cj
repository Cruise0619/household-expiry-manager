package ohos_app_cangjie_entry

import kit.AbilityKit.*
import kit.PerformanceAnalysisKit.Hilog
import ohos.window.WindowStage
import ohos_app_cangjie_entry.repositories.*

public class MainAbility <: UIAbility {
    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        Hilog.info(1, "ExpiryKeeper", "MainAbility created")
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        initializeItemRepository(this.context)
        windowStage.loadContent("EntryView")
    }
}
