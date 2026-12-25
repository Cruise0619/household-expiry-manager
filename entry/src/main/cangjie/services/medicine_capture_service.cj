package ohos_app_cangjie_entry.services

import kit.AbilityKit.*
import kit.CoreFileKit.*
import ohos.ark_interop.*
import ohos.device_info.*
import ohos.base.UIThread
import std.sync.Timer

public class MedicineCaptureResult {
    public var status: String = "failed"
    public var message: String = "识别失败，请重拍或手动填写"
    public var rawText: String = ""
    public var name: String = ""
    public var expiryDate: String = ""
    public var imageUri: String = ""
    public var warning: String = "识别可能有误，请逐项对照包装核对。库存数量需自行填写。"
    public var quantity: String = ""
}

public class AvatarPickResult {
    public var status: String = "failed"
    public var message: String = "头像选择失败，请重试"
    public var avatarUri: String = ""
}

private var captureContext: ?UIAbilityContext = None
private var captureRuntime: ?JSRuntime = None
private var captureBusy: Bool = false
private var avatarPickBusy: Bool = false
private var ocrReady: Bool = false

public func initializeMedicineCapture(context: UIAbilityContext): Unit {
    captureContext = context
}

// System pickers grant access only to the selected image; broad photo-library access is unnecessary.
public func captureMedicinePhoto(fromAlbum: Bool, callback: (MedicineCaptureResult) -> Unit): Unit {
    if (captureBusy) {
        let result = MedicineCaptureResult()
        result.status = "busy"
        result.message = "正在处理上一张照片，请稍候"
        callback(result)
        return
    }
    if (let Some(context) <- captureContext) {
        captureBusy = true
        try {
            if (captureRuntime.isNone()) { captureRuntime = JSRuntime() }
            let js = captureRuntime.getOrThrow().mainContext
            @IfAvailable(level: 24, { =>
                try {
                    js.newScope { => CaptureOperation(js, context, callback).start(fromAlbum) }
                } catch (_: Exception) {
                    captureBusy = false
                    let result = MedicineCaptureResult()
                    result.status = "unsupported"
                    result.message = "当前设备暂不支持照片识别，请手动填写"
                    callback(result)
                }
            }, { =>
                js.postJSTask({ => CaptureOperation(js, context, callback).start(fromAlbum) })
            })
        } catch (_: Exception) {
            captureBusy = false
            let result = MedicineCaptureResult()
            result.status = "unsupported"
            result.message = "当前设备暂不支持照片识别，请手动填写"
            callback(result)
        }
    } else {
        let result = MedicineCaptureResult()
        result.message = "相机尚未准备好，请稍后重试或手动填写"
        callback(result)
    }
}

private func avatarFileExtension(uri: String): String {
    let lower = uri.toAsciiLower()
    if (lower.endsWith(".png")) { return "png" }
    if (lower.endsWith(".webp")) { return "webp" }
    if (lower.endsWith(".gif")) { return "gif" }
    if (lower.endsWith(".bmp")) { return "bmp" }
    if (lower.endsWith(".heic")) { return "heic" }
    if (lower.endsWith(".jpeg")) { return "jpeg" }
    "jpg"
}

// The picker grants access to exactly one chosen image. Copy it into the app
// sandbox before returning, so the avatar remains readable after restart.
public func pickProfileAvatar(callback: (AvatarPickResult) -> Unit): Unit {
    if (avatarPickBusy) {
        let result = AvatarPickResult()
        result.status = "busy"
        result.message = "正在处理上一张头像，请稍候"
        callback(result)
        return
    }
    if (let Some(context) <- captureContext) {
        avatarPickBusy = true
        try {
            if (captureRuntime.isNone()) { captureRuntime = JSRuntime() }
            let js = captureRuntime.getOrThrow().mainContext
            @IfAvailable(level: 24, { =>
                try {
                    // PhotoViewPicker needs the foreground UI thread and the
                    // UI-associated ArkTS scope. This is available from API 24.
                    js.newScope { => AvatarPickOperation(js, context, callback).start() }
                } catch (_: Exception) {
                    avatarPickBusy = false
                    let result = AvatarPickResult()
                    result.message = "无法打开系统相册，请稍后重试"
                    callback(result)
                }
            }, { =>
                avatarPickBusy = false
                let result = AvatarPickResult()
                result.status = "unsupported"
                result.message = "当前系统版本暂不支持从相册选择头像，请升级系统后重试"
                callback(result)
            })
        } catch (_: Exception) {
            avatarPickBusy = false
            let result = AvatarPickResult()
            result.message = "当前设备暂不支持选择头像照片"
            callback(result)
        }
    } else {
        let result = AvatarPickResult()
        result.message = "照片选择器尚未准备好，请稍后重试"
        callback(result)
    }
}

private class AvatarPickOperation {
    private let js: JSContext
    private let ability: UIAbilityContext
    private let callback: (AvatarPickResult) -> Unit
    private let result = AvatarPickResult()
    private var completed = false

    public init(js: JSContext, ability: UIAbilityContext, callback: (AvatarPickResult) -> Unit) {
        this.js = js
        this.ability = ability
        this.callback = callback
    }

    private func finish(status: String, message: String, avatarUri: String): Unit {
        if (completed) { return }
        completed = true
        result.status = status
        result.message = message
        result.avatarUri = avatarUri
        avatarPickBusy = false
        callback(result)
    }

    private func handleSelection(value: JSValue): Unit {
        let uris = value.asObject().getProperty("photoUris").asObject()
        if (uris.getProperty("length").toNumber() < 1.0) {
            finish("cancelled", "已取消选择头像", "")
            return
        }
        let uri = uris.getProperty("0").toString()
        if (uri.isEmpty()) {
            finish("cancelled", "已取消选择头像", "")
            return
        }
        let destPath = ability.filesDir + "/profile_avatar." + avatarFileExtension(uri)
        try {
            let fileApi = js.requireSystemNativeModule("file.fs").asObject()
            let source = fileApi.callMethod("openSync",
                [js.string(uri).toJSValue(), js.number(0).toJSValue()])
            try {
                fileApi.callMethod("copyFileSync",
                    [source.asObject().getProperty("fd"), js.string(destPath).toJSValue()])
            } finally {
                try { fileApi.callMethod("closeSync", [source]) } catch (_: Exception) {}
            }
            let avatarUri = getUriFromPath(destPath)
            finish("success", "头像已选择，请点击保存个人资料", avatarUri)
        } catch (_: Exception) {
            finish("failed", "头像照片复制失败，请换一张照片重试", "")
        }
    }

    public func start(): Unit {
        try {
            let api = js.requireSystemNativeModule("file.photoAccessHelper").asObject()
            let picker = api.getProperty("PhotoViewPicker").asClass().new().asObject()
            let imageType = api.getProperty("PhotoViewMIMETypes").asObject().getProperty("IMAGE_TYPE")
            let options = js.object()
            options.setProperty("MIMEType", imageType)
            options.setProperty("maxSelectNumber", js.number(1).toJSValue())
            let fulfilled = js.function({ context, info =>
                try {
                    handleSelection(info[0])
                } catch (_: Exception) {
                    finish("failed", "无法处理所选头像照片，请重试", "")
                }
                context.undefined().toJSValue()
            })
            let rejected = js.function({ context, info =>
                var code: Float64 = 0.0
                try { code = info[0].asObject().getProperty("code").toNumber() } catch (_: Exception) {}
                if (code == 201.0) {
                    finish("denied", "未获得照片访问许可，请重试", "")
                } else {
                    finish("failed", "头像选择失败（${code}），请重试", "")
                }
                context.undefined().toJSValue()
            })
            picker.callMethod("select", [options.toJSValue()]).asPromise().then(fulfilled, onRejected: rejected)
        } catch (_: Exception) {
            finish("unsupported", "无法打开系统相册，请稍后重试", "")
        }
    }
}

private class CaptureOperation {
    private let js: JSContext
    private let ability: UIAbilityContext
    private let callback: (MedicineCaptureResult) -> Unit
    private let result = MedicineCaptureResult()
    private var source: ?JSObject = None
    private var pixels: ?JSObject = None
    private var file: ?JSValue = None
    private var fs: ?JSObject = None
    private var completed: Bool = false
    private var timeout: ?Timer = None

    public init(js: JSContext, ability: UIAbilityContext, callback: (MedicineCaptureResult) -> Unit) {
        this.js = js
        this.ability = ability
        this.callback = callback
    }

    private func module(name: String): JSObject {
        js.requireSystemNativeModule(name).asObject()
    }

    private func releaseResources(): Unit {
        // Cleanup failures must not hide the original capture/recognition result.
        if (let Some(value) <- pixels) { try { value.callMethod("release", []) } catch (_: Exception) {} }
        if (let Some(value) <- source) { try { value.callMethod("release", []) } catch (_: Exception) {} }
        if (let Some(value) <- file) {
            if (let Some(api) <- fs) { try { api.callMethod("closeSync", [value]) } catch (_: Exception) {} }
        }
        pixels = None
        source = None
        file = None
    }

    private func finish(status: String, message: String): Unit {
        if (completed) { return }
        completed = true
        if (let Some(timer) <- timeout) { timer.cancel() }
        result.status = status
        result.message = message
        releaseResources()
        captureBusy = false
        callback(result)
    }

    private func reject(value: JSValue): Unit {
        var code: Float64 = 0.0
        try { code = value.asObject().getProperty("code").toNumber() } catch (_: Exception) {}
        if (code == 201.0) {
            finish("denied", "未获得相机或照片访问许可，可重试授权或手动填写")
        } else if (code == 801.0 || code == 1008300001.0) {
            finish("unsupported", "此设备不支持该识别能力，请手动填写")
        } else {
            finish("failed", "照片处理失败（${code}），请重试、换张照片或手动填写")
        }
    }

    private func awaitResult(promise: JSValue, success: (JSValue) -> Unit,
        lateCleanup!: (JSValue) -> Unit = { _ => }): Unit {
        let fulfilled = js.function({ context, info =>
            try { if (!completed) { success(info[0]) } else { lateCleanup(info[0]) } } catch (_: Exception) {
                finish("failed", "无法处理这张照片，请重拍或手动填写")
            }
            context.undefined().toJSValue()
        })
        let rejected = js.function({ context, info =>
            reject(info[0])
            context.undefined().toJSValue()
        })
        promise.asPromise().then(fulfilled, onRejected: rejected)
    }

    public func start(fromAlbum: Bool): Unit {
        try {
            if (fromAlbum) {
                let picker = module("file.photoAccessHelper").getProperty("PhotoViewPicker").asClass().new().asObject()
                let options = js.object()
                options.setProperty("MIMEType", js.string("image/*").toJSValue())
                options.setProperty("maxSelectNumber", js.number(1).toJSValue())
                awaitResult(picker.callMethod("select", [options.toJSValue()]), { value =>
                    let uris = value.asObject().getProperty("photoUris").asObject()
                    if (uris.getProperty("length").toNumber() < 1.0) {
                        finish("cancelled", "已取消选择，可继续手动填写")
                    } else {
                        readImage(uris.getProperty("0").toString())
                    }
                })
            } else {
                let profile = js.object()
                profile.setProperty("cameraPosition", js.number(1).toJSValue())
                let types = js.array([js.string("photo").toJSValue()])
                let promise = module("multimedia.cameraPicker").callMethod("pick",
                    [ability.toJSValue(js), types.toJSValue(), profile.toJSValue()])
                awaitResult(promise, { value =>
                    let picked = value.asObject()
                    if (picked.getProperty("resultCode").toNumber() != 0.0) {
                        finish("cancelled", "已取消拍照，可继续手动填写")
                    } else { readImage(picked.getProperty("resultUri").toString()) }
                })
            }
        } catch (_: Exception) {
            finish("unsupported", "无法启动系统拍照或相册，请手动填写")
        }
    }

    private func readImage(uri: String): Unit {
        if (uri == "") { finish("cancelled", "未选择照片，可继续手动填写"); return }
        // Do not time out the user while the system camera/picker is open.
        timeout = Timer.once(45 * Duration.second, { =>
            js.postJSTask({ => finish("timeout", "照片处理超时，请重试或手动填写") })
        })
        result.imageUri = uri
        let fileApi = module("file.fs")
        fs = fileApi
        let opened = fileApi.callMethod("openSync", [js.string(uri).toJSValue(), js.number(0).toJSValue()])
        file = opened
        let imageSource = module("multimedia.image").callMethod("createImageSource",
            [opened.asObject().getProperty("fd")]).asObject()
        source = imageSource
        awaitResult(imageSource.callMethod("getImageInfo", []), { value =>
            let size = value.asObject().getProperty("size").asObject()
            let width = size.getProperty("width").toNumber()
            let height = size.getProperty("height").toNumber()
            if (width < 1.0 || height < 1.0) { finish("failed", "照片无法读取，请换一张照片"); return }
            var ratio = 1.0
            if (width > 2400.0) { ratio = 2400.0 / width }
            if (height * ratio > 2400.0) { ratio = 2400.0 / height }
            let desired = js.object()
            desired.setProperty("width", js.number(Int32(width * ratio)).toJSValue())
            desired.setProperty("height", js.number(Int32(height * ratio)).toJSValue())
            let options = js.object()
            options.setProperty("desiredSize", desired.toJSValue())
            options.setProperty("desiredPixelFormat", js.number(3).toJSValue())
            awaitResult(imageSource.callMethod("createPixelMap", [options.toJSValue()]), { value => recognize(value) },
                lateCleanup: { value => value.asObject().callMethod("release", []); () })
        })
    }

    private func recognizeText(ocr: JSObject, vision: JSObject, configuration: JSObject): Unit {
        awaitResult(ocr.callMethod("recognizeText", [vision.toJSValue(), configuration.toJSValue()]), { value =>
            result.rawText = value.asObject().getProperty("value").toString().trimAscii()
            if (result.rawText == "") {
                finish("empty", "未识别到文字，请拍清药品名称和有效期，或手动填写")
            } else {
                // OCR text is evidence, not verified medicine data. Never infer expiry from manufacture dates.
                let draft = extractMedicineText(result.rawText)
                result.name = draft.name
                result.expiryDate = draft.expiryDate
                result.warning = draft.warning
                finish("success", "已提取照片文字，请对照药盒填写名称和有效期；生产日期不是有效期")
            }
        })
    }

    private func recognize(pixelMap: JSValue): Unit {
        pixels = pixelMap.asObject()
        let vision = js.object()
        vision.setProperty("pixelMap", pixelMap)
        let configuration = js.object()
        configuration.setProperty("isDirectionDetectionSupported", js.boolean(true).toJSValue())
        try {
            // Core Vision Kit's OCR module is an HMS module. It lives in the hms
            // archive directory, and the service must be initialized before use.
            let ocr = js.requireSystemNativeModule("ai.ocr.textRecognition", prefix: "hms").asObject()
            if (ocrReady) {
                recognizeText(ocr, vision, configuration)
            } else {
                awaitResult(ocr.callMethod("init", []), { ready =>
                    if (!ready.toBoolean()) {
                        finish("unsupported", "文字识别服务初始化失败，请手动填写")
                        return
                    }
                    ocrReady = true
                    recognizeText(ocr, vision, configuration)
                })
            }
        } catch (_: Exception) {
            finish("unsupported", "此设备暂不可用文字识别，请对照照片手动填写")
        }
    }
}
