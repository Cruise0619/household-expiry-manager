import { common } from '@kit.AbilityKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { util } from '@kit.ArkTS';

@Entry
@Component
struct AvatarPickerPage {
  private pickerStarted: boolean = false;

  aboutToAppear(): void {
    if (this.pickerStarted) {
      return;
    }
    this.pickerStarted = true;
    hilog.info(0x0000, 'AvatarPicker', 'page appeared, opening picker');
    this.openPicker();
  }

  private finish(resultCode: number, parameters: Record<string, Object>): void {
    const context = getContext(this) as common.UIAbilityContext;
    context.terminateSelfWithResult({
      resultCode: resultCode,
      want: { parameters: parameters }
    });
  }

  private imageExtension(uri: string): string {
    const clean = uri.split('?')[0].split('#')[0];
    const name = clean.substring(clean.lastIndexOf('/') + 1);
    const dot = name.lastIndexOf('.');
    if (dot >= 0) {
      const ext = name.substring(dot + 1).toLowerCase();
      if (ext === 'jpg' || ext === 'jpeg' || ext === 'png' || ext === 'webp' ||
        ext === 'bmp' || ext === 'gif' || ext === 'heic') {
        return ext;
      }
    }
    return 'jpg';
  }

  private async openPicker(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    try {
      const options = new photoAccessHelper.PhotoSelectOptions();
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      options.maxSelectNumber = 1;
      const picker = new photoAccessHelper.PhotoViewPicker();
      const selection = await picker.select(options);
      const uri: string = selection.photoUris.length > 0 ? selection.photoUris[0] : '';
      if (!uri) {
        const empty: Record<string, Object> = {};
        this.finish(1, empty);
        return;
      }

      // Use the application-level sandbox so the Cangjie entry module can read
      // the same private file after the picker ability finishes.
      const dest = context.createModuleContext('entry').filesDir + '/profile_avatar_' +
        util.generateRandomUUID(true) + '.' + this.imageExtension(uri);
      const source = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      try {
        fs.copyFileSync(source.fd, dest);
      } finally {
        fs.closeSync(source);
      }
      const selected: Record<string, Object> = { 'avatarPath': dest };
      this.finish(0, selected);
    } catch (error) {
      const failed: Record<string, Object> = { 'errorMessage': '无法打开系统相册，请重试' };
      this.finish(-1, failed);
    }
  }

  build() {
    Column() {
      Column({ space: 8 }) {
        Text('家庭医药箱')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text('HOME MEDICINE CABINET')
          .fontSize(11)
          .fontColor('#C6E2D5')
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding({ left: 24, right: 24, top: 20, bottom: 20 })
      .backgroundColor('#176B55')

      Column({ space: 18 }) {
        LoadingProgress()
          .width(44)
          .height(44)
          .color('#176B55')
        Text('正在打开系统相册…')
          .fontSize(16)
          .fontColor('#163C30')
        Text('系统相册只会把选中的一张照片交给本应用。')
          .fontSize(13)
          .fontColor('#61766B')
      }
      .layoutWeight(1)
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F5EF')
  }
}

