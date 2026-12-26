import { UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class MedicineCaptureAbility extends UIAbility {
  onCreate(want: Want): void {
    AppStorage.setOrCreate('medicineFromAlbum', want.parameters?.fromAlbum === true);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/MedicineCapturePage', (error) => {
      if (error.code) {
        this.context.terminateSelfWithResult({
          resultCode: -1,
          want: { parameters: { status: 'failed', message: '照片识别页面无法打开，请重试' } }
        });
      }
    });
  }
}
