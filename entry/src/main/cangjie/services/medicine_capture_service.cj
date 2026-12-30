package ohos_app_cangjie_entry.services

import kit.AbilityKit.*
import kit.CoreFileKit.*
import kit.PerformanceAnalysisKit.Hilog
import std.collection.HashMap
import std.collection.ArrayList

private var captureContext: ?UIAbilityContext = None

public func localMedicinePhotos(): Array<String> {
    let photos = ArrayList<String>()
    if (let Some(context) <- captureContext) {
        let directory = context.filesDir + "/imported_photos"
        if (!FileIo.access(directory)) { return photos.toArray() }
        for (name in FileIo.listFile(directory)) {
            let lower = name.toAsciiLower()
            if (!name.contains("/") && !name.contains("\\") &&
                (lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png"))) {
                photos.add(getUriFromPath(directory + "/" + name))
            }
        }
    }
    photos.toArray()
}

public func recognizeLocalMedicinePhoto(uri: String, callback: (MedicineCaptureResult) -> Unit): Unit {
    if (let Some(context) <- captureContext) {
        // Only images in the app's imported-photo collection can enter this route.
        if (localMedicinePhotos().contains(uri)) {
            recognizeMedicineViaBackend(uri, { result =>
                // Local previews use the imported original, not the OCR working copy.
                if (result.imagePath != "") {
                    try { FileIo.unlink(result.imagePath) } catch (_: Exception) {}
                    result.imagePath = ""
                }
                result.imageUri = uri
                callback(result)
            })
            return
        }
    }
    let result = MedicineCaptureResult()
    result.message = "照片已不存在，请刷新后重新选择"
    callback(result)
}

public class MedicineCaptureResult {
    public var status: String = "failed"
    public var message: String = "识别失败，请重拍或手动填写"
    public var rawText: String = ""
    public var name: String = ""
    public var productionDate: String = ""
    public var expiryDate: String = ""
    public var imageUri: String = ""
    public var imagePath: String = ""
    public var warning: String = "识别可能有误，请逐项对照包装核对；规格不是库存数量。"
}

private class CaptureState { public var returned = false }

private var captureBusy = false
private var previewPath: String = ""

public func releaseMedicinePreview(): Unit {
    if (previewPath != "") {
        try { FileIo.unlink(previewPath) } catch (_: Exception) {}
        previewPath = ""
    }
}

public func initializeMedicineCapture(context: UIAbilityContext): Unit {
    captureContext = context
    // Previous-process previews are not medicine records and have no surviving owner.
    try {
        for (name in FileIo.listFile(context.filesDir)) {
            if (name.startsWith("medicine_") && name.endsWith(".jpg") && !name.contains("/")) {
                try { FileIo.unlink(context.filesDir + "/" + name) } catch (_: Exception) {}
            }
        }
    } catch (_: Exception) {}
}

// Invoke system photo APIs on their bound JS thread; no cross-language UIAbility.
public func captureMedicineDirect(fromAlbum: Bool, callback: (MedicineCaptureResult) -> Unit): Unit {
    let result = MedicineCaptureResult()
    if (captureBusy) {
        result.status = "busy"
        result.message = "正在处理上一张照片，请稍候"
        callback(result)
        return
    }
    if (let Some(context) <- captureContext) {
        captureBusy = true
        let state = CaptureState()
        let complete = { value: MedicineCaptureResult =>
            if (!state.returned) {
                state.returned = true
                captureBusy = false
                if (value.status == "success") {
                    releaseMedicinePreview()
                    previewPath = value.imagePath
                }
                callback(value)
            }
        }
        directMedicineCapture(context, fromAlbum, complete)
    } else {
        result.message = "照片识别尚未准备好，请重新打开应用"
        callback(result)
    }
}
