package ohos_app_cangjie_entry.services

import kit.AbilityKit.*
import kit.CoreFileKit.*
import std.collection.HashMap
import ohos.business_exception.BusinessException

public class MedicineCaptureResult {
    public var status: String = "failed"
    public var message: String = "识别失败，请重拍或手动填写"
    public var rawText: String = ""
    public var name: String = ""
    public var productionDate: String = ""
    public var expiryDate: String = ""
    public var imageUri: String = ""
    public var warning: String = "识别可能有误，请逐项对照包装核对；规格不是库存数量。"
}

private var captureContext: ?UIAbilityContext = None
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

private func captureString(want: Want, key: String): String {
    if (let Some(value) <- want.parameters.get(key)) {
        match (value) {
            case WantValueType.StringValue(text) => return text
            case _ => ()
        }
    }
    ""
}

// A private ArkTS UIAbility owns system pickers and OCR. Ability results return
// on the application's UI thread, without crossing an independent JSRuntime.
public func captureMedicinePhoto(fromAlbum: Bool, callback: (MedicineCaptureResult) -> Unit): Unit {
    let result = MedicineCaptureResult()
    if (captureBusy) {
        result.status = "busy"
        result.message = "正在处理上一张照片，请稍候"
        callback(result)
        return
    }
    if (let Some(context) <- captureContext) {
        captureBusy = true
        try {
            let parameters = HashMap<String, WantValueType>()
            parameters.add("fromAlbum", WantValueType.BoolValue(fromAlbum))
            let want = Want(bundleName: "com.cangjiecup.expirykeeper", moduleName: "avatar_picker",
                abilityName: "MedicineCaptureAbility", parameters: parameters)
            context.startAbilityForResult(want, { error: ?BusinessException, data: ?AbilityResult =>
                captureBusy = false
                if (error.isSome()) {
                    result.message = "无法打开照片识别，请确认应用完整安装后重试"
                } else if (let Some(payload) <- data) {
                    let status = captureString(payload.want, "status")
                    if (status == "") {
                        result.status = "cancelled"
                        result.message = "已取消选择，填写内容已保留"
                    } else {
                        result.status = status
                        result.message = captureString(payload.want, "message")
                        let path = captureString(payload.want, "imagePath")
                        let directory = context.filesDir
                        let parts = path.split("/")
                        if (path.startsWith(directory + "/medicine_") && !path.contains("..") &&
                            !path.contains("\\") && path == directory + "/" + parts[parts.size - 1]) {
                            if (status == "success") {
                                releaseMedicinePreview()
                                previewPath = path
                                result.imageUri = getUriFromPath(path)
                            }
                        }
                        if (status == "success") {
                            result.rawText = captureString(payload.want, "rawText")
                            if (result.rawText == "" || result.rawText.size > 64000) {
                                result.status = "failed"
                                result.rawText = ""
                                result.message = "识别文字无效，请重拍药品名称与有效期"
                            } else {
                                let draft = extractMedicineText(result.rawText)
                                result.name = draft.name
                                result.expiryDate = draft.expiryDate
                                result.productionDate = draft.productionDate
                                result.warning = draft.warning
                            }
                        }
                    }
                } else {
                    result.status = "cancelled"
                    result.message = "已取消选择，填写内容已保留"
                }
                callback(result)
            })
        } catch (_: Exception) {
            captureBusy = false
            result.message = "无法打开照片识别，请重试或手动填写"
            callback(result)
        }
    } else {
        result.message = "照片识别尚未准备好，请重新打开应用"
        callback(result)
    }
}

