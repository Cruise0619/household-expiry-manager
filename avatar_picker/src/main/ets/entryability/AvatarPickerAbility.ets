import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

export default class AvatarPickerAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0x0000, 'AvatarPicker', 'onWindowStageCreate');
    windowStage.loadContent('pages/AvatarPickerPage', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'AvatarPicker', 'loadContent failed: %{public}d %{public}s', err.code, err.message);
        this.context.terminateSelfWithResult({
          resultCode: -1,
          want: { parameters: { 'errorMessage': '头像选择页面加载失败' } }
        });
      } else {
        hilog.info(0x0000, 'AvatarPicker', 'loadContent success');
      }
    });
  }
}
