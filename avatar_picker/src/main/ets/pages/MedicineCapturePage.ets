import { common } from '@kit.AbilityKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { image } from '@kit.ImageKit';
import { textRecognition } from '@kit.CoreVisionKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { hilog } from '@kit.PerformanceAnalysisKit';

// A timed-out page may leave a native promise running. Serialize OCR until it settles.
let recognitionActive: boolean = false;

@Entry
@Component
struct MedicineCapturePage {
  @State private message: string = '正在打开系统选择器…';
  @State private canReturn: boolean = false;
  private started: boolean = false;
  private finished: boolean = false;
  private timer: number = -1;
  private previewPath: string = '';
  private processing: boolean = false;
  private pendingStatus: string = '';
  private pendingMessage: string = '';
  private pendingText: string = '';

  aboutToAppear(): void {
    if (this.started) { return; }
    this.started = true;
    this.capture();
  }

  aboutToDisappear(): void {
    // The underlying promise retains its own resources until it settles.
    if (this.timer >= 0) { clearTimeout(this.timer); }
    this.finished = true;
  }

  private async finish(status: string, message: string, rawText: string = ''): Promise<void> {
    if (this.finished) { return; }
    if (this.processing && status !== 'timeout') {
      this.pendingStatus = status;
      this.pendingMessage = message;
      this.pendingText = rawText;
      return;
    }
    this.finished = true;
    if (this.timer >= 0) { clearTimeout(this.timer); }
    const context = getContext(this) as common.UIAbilityContext;
    const parameters: Record<string, Object> = {
      'status': status, 'message': message, 'rawText': rawText, 'imagePath': this.previewPath
    };
    try {
      await context.terminateSelfWithResult({ resultCode: 0, want: { parameters: parameters } });
    } catch (_error) {
      this.finished = false;
      this.message = '返回录入页失败，请按系统返回键';
      this.canReturn = true;
    }
  }

  private async capture(): Promise<void> {
    if (recognitionActive) {
      await this.finish('busy', '上一张照片仍在处理中，请稍后重试；若持续无响应请重启应用');
      return;
    }
    recognitionActive = true;
    this.processing = true;
    const context = getContext(this) as common.UIAbilityContext;
    let source: image.ImageSource | undefined = undefined;
    let pixels: image.PixelMap | undefined = undefined;
    let file: fs.File | undefined = undefined;
    let initialized: boolean = false;
    let stage: string = 'picker';
    let cachePath: string = '';
    try {
      const fromAlbum = AppStorage.get<boolean>('medicineFromAlbum') === true;
      let uri: string = '';
      cachePath = context.createModuleContext('entry').filesDir + '/medicine_' + util.generateRandomUUID(true) + '.jpg';
      if (fromAlbum) {
        const options = new photoAccessHelper.PhotoSelectOptions();
        options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
        options.maxSelectNumber = 1;
        const picked = await new photoAccessHelper.PhotoViewPicker().select(options);
        if (picked.photoUris.length > 0) { uri = picked.photoUris[0]; }
      } else {
        const target = fs.openSync(cachePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
        fs.closeSync(target);
        const picked = await cameraPicker.pick(context, [cameraPicker.PickerMediaType.PHOTO], {
          cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK,
          saveUri: fileUri.getUriFromPath(cachePath)
        });
        if (picked.resultCode === 0) { uri = picked.resultUri; }
      }
      if (!uri) {
        try { if (fs.accessSync(cachePath)) { fs.unlinkSync(cachePath); } } catch (_error) {}
        await this.finish('cancelled', '已取消选择，填写内容已保留');
        return;
      }
      if (this.finished) { return; }
      this.message = '正在本机读取图片并识别文字…';
      this.timer = setTimeout(() => {
        this.message = '识别耗时较长，可返回手动录入。请换一张清晰照片重试。';
        this.canReturn = true;
      }, 45000);
      stage = 'decode';
      const pickedFile = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      try {
        if (fromAlbum) { fs.copyFileSync(pickedFile.fd, cachePath); }
      } finally { fs.closeSync(pickedFile); }
      this.previewPath = cachePath;
      file = fs.openSync(cachePath, fs.OpenMode.READ_ONLY);
      source = image.createImageSource(file.fd);
      const info = await source.getImageInfo();
      const ratio = Math.min(1, 2400 / info.size.width, 2400 / info.size.height);
      pixels = await source.createPixelMap({
        desiredSize: {
          width: Math.max(1, Math.floor(info.size.width * ratio)),
          height: Math.max(1, Math.floor(info.size.height * ratio))
        },
        desiredPixelFormat: image.PixelMapFormat.RGBA_8888
      });
      if (this.finished) { return; }
      stage = 'ocr-init';
      initialized = await textRecognition.init();
      if (!initialized) {
        await this.finish('unsupported', '此设备的文字识别服务不可用，请对照照片手动填写');
        return;
      }
      if (this.finished) { return; }
      stage = 'ocr';
      const recognized = await textRecognition.recognizeText({ pixelMap: pixels }, {
        isDirectionDetectionSupported: true
      });
      // Keep native line boundaries: parsers must not confuse batch/production dates with expiry.
      const lines: string[] = [];
      for (const block of recognized.blocks) {
        for (const line of block.lines) { lines.push(line.value); }
      }
      const text = (lines.length > 0 ? lines.join('\n') : recognized.value).trim();
      if (text.length > 16000) {
        await this.finish('failed', '图片中文字过多，请只拍摄药品名称或有效期区域');
      } else if (!text) {
        await this.finish('empty', '没有识别到文字，请拍清药品名称和有效期，或手动填写');
      } else {
        await this.finish('success', '已提取照片文字，请对照药盒核对后保存', text);
      }
    } catch (error) {
      const code = (error as BusinessError).code;
      hilog.error(0, 'MedicineCapture', 'stage=%{public}s code=%{public}d', stage, code);
      const message = code === 201 ? '未获得访问许可，请重试或手动填写' :
        '照片处理失败，请重试或手动填写（' + code + '）';
      await this.finish('failed', message);
    } finally {
      // Never release buffers while a native recognition promise is still using them.
      if (pixels) { try { await pixels.release(); } catch (_error) {} }
      if (source) { try { await source.release(); } catch (_error) {} }
      if (file) { try { fs.closeSync(file); } catch (_error) {} }
      if (initialized) { try { await textRecognition.release(); } catch (_error) {} }
      if (this.pendingStatus !== 'success' || this.finished) {
        try { if (cachePath && fs.accessSync(cachePath)) { fs.unlinkSync(cachePath); } } catch (_error) {}
        this.previewPath = '';
      }
      this.processing = false;
      recognitionActive = false;
      if (!this.finished && this.pendingStatus) {
        await this.finish(this.pendingStatus, this.pendingMessage, this.pendingText);
      }
    }
  }

  build() {
    Column({ space: 20 }) {
      Text('药盒文字识别').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#163C30')
      LoadingProgress().width(48).height(48).color('#176B55')
      Text(this.message).fontSize(16).fontColor('#38584B').textAlign(TextAlign.Center)
      Text('识别在本机完成，结果需对照实物核对。').fontSize(13).fontColor('#61766B')
      if (this.canReturn) {
        Button('返回手动录入').backgroundColor('#176B55')
          .onClick(() => { this.finish('timeout', '识别未完成，请对照照片手动填写'); })
      }
    }.width('100%').height('100%').padding(28).justifyContent(FlexAlign.Center).backgroundColor('#F3F5EF')
  }
}

