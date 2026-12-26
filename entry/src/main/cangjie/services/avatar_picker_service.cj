package ohos_app_cangjie_entry.services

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
    cleanupProfileAvatars(currentProfile().avatar)
}

public func cleanupProfileAvatars(draftUri: String): Unit {
    if (let Some(context) <- avatarPickerContext) {
        let savedUri = currentProfile().avatar
        try {
            for (name in FileIo.listFile(context.filesDir)) {
                if (name.startsWith("profile_avatar_") && !name.contains("/")) {
                    let path = context.filesDir + "/" + name
                    let uri = getUriFromPath(path)
                    if (uri != savedUri && uri != draftUri) {
                        try { FileIo.unlink(path) } catch (_: Exception) {}
                    }
                }
            }
        } catch (_: Exception) {}
    }
}

private func selectedAvatarPath(want: Want, context: UIAbilityContext): String {
    if (let Some(value) <- want.parameters.get("avatarPath")) {
        match (value) {
            case WantValueType.StringValue(path) =>
                // Accept only this app's private, uniquely named picker output.
                let prefix = context.filesDir + "/profile_avatar_"
                if (!path.startsWith(prefix) || path.contains("..") || path.contains("\\")) { return "" }
                let name = path.split("/")
                let fileName = name[name.size - 1]
                if (path != context.filesDir + "/" + fileName) { return "" }
                let file = FileIo.open(path)
                FileIo.close(file)
                return getUriFromPath(path)
            case _ => ()
        }
    }
    ""
}

public func pickAvatarFromGallery(callback: (AvatarPickerResult) -> Unit): Unit {
    let result = AvatarPickerResult()
    if (let Some(context) <- avatarPickerContext) {
        try {
            let want = Want(bundleName: "com.cangjiecup.expirykeeper",
                abilityName: "AvatarPickerAbility", moduleName: "avatar_picker")
            context.startAbilityForResult(want, { err: ?BusinessException, data: ?AbilityResult =>
                if (let Some(error) <- err) {
                    result.message = "无法打开系统相册（${error.code}），请稍后重试"
                } else if (let Some(payload) <- data) {
                    if (payload.resultCode == 1) {
                        result.status = "cancelled"
                        result.message = "已取消选择头像"
                    } else if (payload.resultCode == 0) {
                        try {
                            result.avatarUri = selectedAvatarPath(payload.want, context)
                            if (!result.avatarUri.isEmpty()) {
                                result.status = "success"
                                result.message = "头像已选择，请点击保存个人资料"
                                cleanupProfileAvatars(result.avatarUri)
                            } else {
                                result.message = "没有取得所选照片，请重试"
                            }
                        } catch (_: Exception) {
                            result.message = "照片无法读取，请换一张重试"
                        }
                    } else {
                        result.message = "头像选择失败，请重试"
                    }
                } else {
                    result.status = "cancelled"
                    result.message = "已取消选择头像"
                }
                callback(result)
            })
        } catch (_: Exception) {
            result.message = "无法打开系统相册，请稍后重试"
            callback(result)
        }
    } else {
        result.message = "照片选择器尚未准备好，请稍后重试"
        callback(result)
    }
}

