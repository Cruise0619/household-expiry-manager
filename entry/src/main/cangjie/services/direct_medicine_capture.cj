package ohos_app_cangjie_entry.services

import kit.AbilityKit.*
import kit.PerformanceAnalysisKit.Hilog
import ohos.ark_interop.*
import ohos.base.launch
import ohos.device_info.*
import kit.CoreFileKit.*
import std.sync.Timer
import std.time.DateTime

private var photoRuntime: ?JSRuntime = None
private var recognitionRunning = false

public func directMedicineCapture(ability: UIAbilityContext, album: Bool,
    callback: (MedicineCaptureResult) -> Unit): Unit {
    try {
        if (photoRuntime.isNone()) { photoRuntime = JSRuntime() }
        let js = photoRuntime.getOrThrow().mainContext
        Hilog.info(0, "CaptureDirect", "bound thread: ${js.isInBindThread()}")
        @IfAvailable(level: 24, { =>
            if (js.isInBindThread()) {
                js.newScope({ => DirectPhotoRequest(js, ability, callback).start(album) })
            } else {
                js.postJSTask({ => DirectPhotoRequest(js, ability, callback).start(album) })
            }
        }, { => js.postJSTask({ => DirectPhotoRequest(js, ability, callback).start(album) }) })

    } catch (e: Exception) {
        Hilog.error(0, "CaptureDirect", "runtime: ${e.message}")
        let result = MedicineCaptureResult()
        result.message = "照片服务启动失败，请重试"
        callback(result)
    }
}

private class DirectPhotoRequest {
    private let js: JSContext
    private let ability: UIAbilityContext
    private let callback: (MedicineCaptureResult) -> Unit
    public init(js: JSContext, ability: UIAbilityContext, callback: (MedicineCaptureResult) -> Unit) {
        this.js = js
        this.ability = ability
        this.callback = callback
    }
    private var done = false
    private var timer: ?Timer = None
    private var source: ?JSObject = None
    private var pixels: ?JSObject = None
    private var opened: ?JSObject = None
    private var fileApi: ?JSObject = None
    private var ocr: ?JSObject = None
    private var ocrInitialized = false
    private var path = ""
    private func finish(message: String, status!: String = "failed", raw!: String = ""): Unit {
        if (done) { return }
        done = true
        if (let Some(value) <- timer) { value.cancel() }
        let result = MedicineCaptureResult()
        result.status = status
        result.message = message
        if (status == "success") {
            result.rawText = raw
            result.imageUri = getUriFromPath(path)
            result.imagePath = path
            let draft = extractMedicineText(raw)
            result.name = draft.name
            result.productionDate = draft.productionDate
            result.expiryDate = draft.expiryDate
            result.warning = draft.warning
        }
        launch({ => callback(result) })
    }
    private func cleanup(keep: Bool): Unit {
        // Called only once the native recognition callback has settled.
        if (ocrInitialized) {
            if (let Some(api) <- ocr) { try { api.callMethod("release", []); () } catch (_: Exception) {} }
            ocrInitialized = false
        }
        if (let Some(value) <- pixels) { try { value.callMethod("release", []); () } catch (_: Exception) {} }
        if (let Some(value) <- source) { try { value.callMethod("release", []); () } catch (_: Exception) {} }
        if (let Some(api) <- fileApi) {
            if (let Some(file) <- opened) { try { api.callMethod("closeSync", [file.toJSValue()]); () } catch (_: Exception) {} }
        }
        if (!keep && path != "") { try { FileIo.unlink(path) } catch (_: Exception) {} }
        recognitionRunning = false
    }

    private func runRecognition(ocr: JSObject, vision: JSObject, config: JSObject): Unit {
        ocr.callMethod("recognizeText", [vision.toJSValue(), config.toJSValue(), js.function({ context, info =>
            var keep = false
            try {
                if (!info[0].isUndefined() && !info[0].isNull()) {
                    finish("文字识别失败，请换张清晰照片或手动填写")
                } else {
                    let text = info[1].asObject().getProperty("value").toString().trimAscii()
                    if (text == "" || text.size > 64000) { finish("未取得有效文字，请重拍或手动填写") }
                    else if (!done) {
                        keep = true
                        finish("已提取照片文字，请逐项核对后保存", status: "success", raw: text)
                    }
                }
            } catch (e: Exception) {
                Hilog.error(0, "CaptureDirect", "OCR result: ${e.message}")
                finish("无法读取识别结果，请手动填写")
            }
            cleanup(keep)
            context.undefined().toJSValue()
        }).toJSValue()])
    }
    public func read(uri: String): Unit {
        if (recognitionRunning) { finish("上一张照片尚未处理完，请稍后重试"); return }
        recognitionRunning = true
        if (let Some(value) <- timer) { value.cancel() }
        timer = Timer.once(45 * Duration.second, { =>
            launch({ => finish("识别超时，请手动填写；照片处理尚未结束", status: "timeout") })
        })
        try {
            let fs = js.requireSystemNativeModule("file.fs").asObject()
            fileApi = fs
            let input = fs.callMethod("openSync", [js.string(uri).toJSValue(), js.number(0).toJSValue()])
            path = ability.filesDir + "/medicine_" + DateTime.now().toUnixTimeStamp().toString() + ".jpg"
            try { fs.callMethod("copyFileSync", [input.asObject().getProperty("fd"), js.string(path).toJSValue()]) }
            finally { fs.callMethod("closeSync", [input]); () }
            let file = fs.callMethod("openSync", [js.string(path).toJSValue(), js.number(0).toJSValue()]).asObject()
            opened = file
            let imageApi = js.requireSystemNativeModule("multimedia.image").asObject()
            let imageSource = imageApi.callMethod("createImageSource", [file.getProperty("fd")]).asObject()
            source = imageSource
            let size = imageSource.callMethod("getImageInfoSync", []).asObject().getProperty("size").asObject()
            let width = size.getProperty("width").toNumber()
            let height = size.getProperty("height").toNumber()
            if (width < 1.0 || height < 1.0) { throw Exception("Invalid image dimensions") }
            var ratio = 1.0
            if (width > 2400.0) { ratio = 2400.0 / width }
            if (height * ratio > 2400.0) { ratio = 2400.0 / height }
            let desired = js.object()
            desired.setProperty("width", js.number(Int32(width * ratio)).toJSValue())
            desired.setProperty("height", js.number(Int32(height * ratio)).toJSValue())
            let options = js.object()
            options.setProperty("desiredSize", desired.toJSValue())
            options.setProperty("desiredPixelFormat", js.number(3).toJSValue())
            let pixelMap = imageSource.callMethod("createPixelMapSync", [options.toJSValue()])
            pixels = pixelMap.asObject()
            let vision = js.object()
            vision.setProperty("pixelMap", pixelMap)
            let config = js.object()
            config.setProperty("isDirectionDetectionSupported", js.boolean(true).toJSValue())
            let ocrApi = js.requireSystemNativeModule("ai.ocr.textRecognition", prefix: "hms").asObject()
            this.ocr = ocrApi
            let initSucceeded = js.function({ context, info =>
                var ready = false
                try { ready = info[0].toBoolean() } catch (_: Exception) {}
                ocrInitialized = ready
                if (done) {
                    cleanup(false)
                    return context.undefined().toJSValue()
                }
                if (!done) {
                    if (ready) {
                        ocrInitialized = true
                        try { runRecognition(ocrApi, vision, config) } catch (e: Exception) {
                            finish("文字识别启动失败，请手动填写")
                            cleanup(false)
                        }
                    } else {
                        finish("文字识别服务初始化失败，请手动填写")
                        cleanup(false)
                    }
                }
                context.undefined().toJSValue()
            })
            let initFailed = js.function({ context, info =>
                if (!done) {
                    finish("文字识别服务初始化失败，请手动填写")
                }
                cleanup(false)
                context.undefined().toJSValue()
            })
            ocrApi.callMethod("init", []).asPromise().then(initSucceeded, onRejected: initFailed)
        } catch (e: Exception) {
            Hilog.error(0, "CaptureDirect", "image/OCR: ${e.message}")
            cleanup(false)
            finish("此设备图片识别不可用，请手动填写")
        }
    }
    public func start(album: Bool): Unit {
        Hilog.info(0, "CaptureDirect", "start picker")
        timer = Timer.once(120 * Duration.second, { =>
            launch({ => finish("照片选择未返回，请返回应用后重试", status: "timeout") })
        })
        try {
            var promise: JSValue
            if (album) {
                // The compatibility picker accepts an explicit UIAbilityContext.
                // The newer implicit-context picker cannot locate this Cangjie UIAbility.
                let pickerApi = js.requireSystemNativeModule("file.picker").asObject()
                let picker = pickerApi.getProperty("PhotoViewPicker").asClass().new([ability.toJSValue(js)])
                let options = js.object()
                options.setProperty("MIMEType", js.string("image/*").toJSValue())
                options.setProperty("maxSelectNumber", js.number(1).toJSValue())
                promise = picker.asObject().callMethod("select", [options.toJSValue()])
            } else {
                let profile = js.object()
                profile.setProperty("cameraPosition", js.number(1).toJSValue())
                promise = js.requireSystemNativeModule("multimedia.cameraPicker").asObject().callMethod("pick",
                    [ability.toJSValue(js), js.array([js.string("photo").toJSValue()]).toJSValue(), profile.toJSValue()])
            }
            promise.asPromise().then(js.function({ context, info =>
                Hilog.info(0, "CaptureDirect", "picker completed")
                if (done) { return context.undefined().toJSValue() }
                try {
                    let picked = info[0].asObject()
                    var uri = ""
                    if (album) {
                        let selected = picked.getProperty("photoUris").asArray()
                        if (selected.size == 1) { uri = selected[0].toString() }
                    } else if (!album) { uri = picked.getProperty("resultUri").toString() }
                    if (uri == "" || (!album && picked.getProperty("resultCode").toNumber() != 0.0)) {
                        finish("已取消照片选择，填写内容已保留", status: "cancelled")
                    } else { read(uri) }
                } catch (_: Exception) { finish("照片结果无效，请重试") }
                context.undefined().toJSValue()
            }), onRejected: js.function({ context, info =>
                Hilog.error(0, "CaptureDirect", "picker: ${info[0].toString()}")
                finish("照片选择未完成，请重试")
                context.undefined().toJSValue()
            }))
        } catch (e: Exception) {
            Hilog.error(0, "CaptureDirect", "picker launch: ${e.message}")
            finish(if (album) { "无法打开系统照片选择器，请重试或使用真机" }
                else { "无法打开系统相机；模拟器可能未安装相机，请从相册选择或使用真机" })
        }
    }
}

public func recognizeSelectedMedicinePhoto(ability: UIAbilityContext, uri: String,
    callback: (MedicineCaptureResult) -> Unit): Unit {
    try {
        if (photoRuntime.isNone()) { photoRuntime = JSRuntime() }
        let js = photoRuntime.getOrThrow().mainContext
        @IfAvailable(level: 24, { =>
            js.newScope({ => DirectPhotoRequest(js, ability, callback).read(uri) })
        }, { =>
            let result = MedicineCaptureResult()
            result.message = "当前系统版本不支持照片识别，请手动填写"
            callback(result)
        })
    } catch (e: Exception) {
        Hilog.error(0, "CaptureDirect", "OCR setup: ${e.message}")
        let result = MedicineCaptureResult()
        result.message = "照片识别启动失败，请重试"
        callback(result)
    }
}
