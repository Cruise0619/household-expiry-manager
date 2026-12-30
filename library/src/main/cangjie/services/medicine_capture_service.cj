package ohos_app_cangjie_common_library.services

import kit.AbilityKit.*
import kit.CoreFileKit.*
import std.collection.ArrayList
import ohos_app_cangjie_common_library.models.*

public interface IMedicineCaptureService {
    func localPhotos(): Array<String>
    func recognizePhotos(uris: Array<String>, callback: (MedicineCaptureResult) -> Unit): Unit
    func releasePreview(): Unit
}

/// File-backed photo collection and sequential OCR client for one medicine batch.
/// The network call runs asynchronously in spawn; callbacks receive final UI data.
public class MedicineCaptureService <: IMedicineCaptureService {
    private let context: UIAbilityContext
    private var previewPath: String = ""

    public init(context: UIAbilityContext) {
        this.context = context
        // Previous-process previews are not medicine records and have no surviving owner.
        try {
            for (name in FileIo.listFile(context.filesDir)) {
                if (name.startsWith("medicine_") && name.endsWith(".jpg") && !name.contains("/")) {
                    try { FileIo.unlink(context.filesDir + "/" + name) } catch (_: Exception) {}
                }
            }
        } catch (_: Exception) {}
    }

    public func localPhotos(): Array<String> {
        let photos = ArrayList<String>()
        let directory = context.filesDir + "/imported_photos"
        if (!FileIo.access(directory)) { return photos.toArray() }
        for (name in FileIo.listFile(directory)) {
            let lower = name.toAsciiLower()
            if (!name.contains("/") && !name.contains("\\") &&
                (lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png"))) {
                photos.add(getUriFromPath(directory + "/" + name))
            }
        }
        photos.toArray()
    }

    public func recognizePhotos(uris: Array<String>, callback: (MedicineCaptureResult) -> Unit): Unit {
        if (uris.size == 0) {
            let result = MedicineCaptureResult()
            result.message = "请至少选择一张照片"
            callback(result)
            return
        }
        let available = localPhotos()
        for (uri in uris) {
            if (!available.contains(uri)) {
                let result = MedicineCaptureResult()
                result.message = "部分照片已不存在，请刷新后重新选择"
                callback(result)
                return
            }
        }
        LocalPhotoBatch(uris, callback).start()
    }

    public func releasePreview(): Unit {
        if (previewPath != "") {
            try { FileIo.unlink(previewPath) } catch (_: Exception) {}
            previewPath = ""
        }
    }
}

// Photos selected in one batch are treated as different sides of the same
// medicine package. OCR each photo separately, then merge the visible fields.
private class LocalPhotoBatch {
    private let uris: Array<String>
    private let callback: (MedicineCaptureResult) -> Unit
    private var index: Int64 = 0
    private var rawText = ""
    private var recognizedCount: Int64 = 0
    private var emptyCount: Int64 = 0
    private var failureMessage = ""
    private var finished = false

    public init(uris: Array<String>, callback: (MedicineCaptureResult) -> Unit) {
        this.uris = uris
        this.callback = callback
    }

    public func start(): Unit { next() }

    private func next(): Unit {
        if (finished) { return }
        if (index >= uris.size) {
            finish()
            return
        }
        let uri = uris[index]
        index += 1
        recognizeMedicineViaBackend(uri, { result =>
            if (result.status == "success") {
                recognizedCount += 1
                if (rawText != "") { rawText += "\n" }
                rawText += result.rawText
                next()
            } else if (result.status == "empty") {
                emptyCount += 1
                next()
            } else {
                failureMessage = result.message
                finish()
            }
        })
    }

    private func finish(): Unit {
        if (finished) { return }
        finished = true
        let result = MedicineCaptureResult()
        result.imageUri = uris[0]
        if (recognizedCount > 0) {
            let draft = extractMedicineText(rawText)
            result.status = "success"
            result.rawText = rawText
            result.name = draft.name
            result.productionDate = draft.productionDate
            result.expiryDate = draft.expiryDate
            result.warning = draft.warning
            var message = "已从 ${recognizedCount} 张照片中合并识别，请核对；空白字段需补拍或手动填写"
            if (emptyCount > 0) { message += "；${emptyCount} 张未识别到清晰字段" }
            if (failureMessage != "") { message += "；部分照片处理失败" }
            result.message = message
            if (emptyCount > 0) { result.warning += " 有 ${emptyCount} 张照片未识别到清晰字段。" }
            if (failureMessage != "") { result.warning += " 部分照片处理失败，结果可能不完整。" }
        } else if (failureMessage != "") {
            result.status = "failed"
            result.message = failureMessage
        } else {
            result.status = "failed"
            result.message = "没有识别到清晰的药名或日期，请换图或手动填写"
        }
        callback(result)
    }
}
