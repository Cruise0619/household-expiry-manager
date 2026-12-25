package ohos_app_cangjie_entry.services

import std.collection.{ArrayList, HashMap}
import kit.AbilityKit.*
import kit.CoreFileKit.*
import ohos.business_exception.BusinessException

public class AvatarPickerResult {
    public var status: String = "failed"
    public var message: String = "头像选择失败，请重试"
    public var avatarUri: String = ""
}

private var avatarPickerContext: ?UIAbilityContext = None

public func initializeAvatarPicker(context: UIAbilityContext): Unit {
    avatarPickerContext = context
}

private func collectAvatarUris(value: WantValueType, uris: ArrayList<String>): Unit {
    match (value) {
        case WantValueType.StringValue(text) =>
            if (!text.isEmpty()) { uris.add(text) }
        case WantValueType.ArrayValue(items) =>
            for (item in items) { collectAvatarUris(item, uris) }
        case _ => ()
    }
}

private func avatarUris(want: Want): Array<String> {
    let uris = ArrayList<String>()
    if (let Some(value) <- want.parameters.get("select-item-list")) {
        collectAvatarUris(value, uris)
    }
    uris.toArray()
}

private func avatarExtension(uri: String): String {
    let clean = uri.split("?")[0].split("#")[0].toAsciiLower()
    if (clean.endsWith(".png")) { return "png" }
    if (clean.endsWith(".webp")) { return "webp" }
    if (clean.endsWith(".gif")) { return "gif" }
    if (clean.endsWith(".bmp")) { return "bmp" }
    if (clean.endsWith(".heic")) { return "heic" }
    if (clean.endsWith(".jpeg")) { return "jpeg" }
    "jpg"
}

private func copyAvatar(context: UIAbilityContext, sourceUri: String): String {
    let dest = context.filesDir + "/profile_avatar." + avatarExtension(sourceUri)
    let source = FileIo.open(sourceUri)
    try {
        FileIo.copyFile(source.fd, dest)
    } finally {
        FileIo.close(source)
    }
    getUriFromPath(dest)
}

public func pickAvatarFromGallery(callback: (AvatarPickerResult) -> Unit): Unit {
    let result = AvatarPickerResult()
    if (let Some(context) <- avatarPickerContext) {
        try {
            // This is the public action used by the system media picker. It
            // opens the gallery directly, without needing an ArkTS page.
            let parameters = HashMap<String, WantValueType>()
            parameters.add("uri", WantValueType.StringValue("singleselect"))
            parameters.add("filterMediaType", WantValueType.StringValue("FILTER_MEDIA_TYPE_IMAGE"))
            parameters.add("maxSelectCount", WantValueType.Int64Value(1))
            let want = Want(
                bundleName: "com.huawei.hmos.photos",
                abilityName: "com.huawei.hmos.photos.MainAbility",
                moduleName: "phone_photos",
                action: "ohos.want.action.photoPicker",
                dataType: "singleselect",
                parameters: parameters)
            context.startAbilityForResult(want, { err: ?BusinessException, data: ?AbilityResult =>
                if (let Some(error) <- err) {
                    result.status = "failed"
                    result.message = "无法打开系统相册（${error.code}），请稍后重试"
                } else if (let Some(payload) <- data) {
                    if (payload.resultCode != 0) {
                        result.status = "cancelled"
                        result.message = "已取消选择头像"
                    } else {
                        let uris = avatarUris(payload.want)
                        if (uris.isEmpty()) {
                            result.status = "failed"
                            result.message = "没有取得所选照片，请重试"
                        } else {
                            try {
                                result.avatarUri = copyAvatar(context, uris[0])
                                result.status = "success"
                                result.message = "头像已选择，请点击保存个人资料"
                            } catch (_: Exception) {
                                result.status = "failed"
                                result.message = "照片无法读取，请换一张重试"
                            }
                        }
                    }
                } else {
                    result.status = "cancelled"
                    result.message = "已取消选择头像"
                }
                callback(result)
            })
        } catch (e: BusinessException) {
            result.status = "failed"
            result.message = "无法打开系统相册，请稍后重试"
            callback(result)
        }
    } else {
        result.message = "照片选择器尚未准备好，请稍后重试"
        callback(result)
    }
}
