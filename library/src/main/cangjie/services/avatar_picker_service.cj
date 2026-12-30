package ohos_app_cangjie_common_library.services

import kit.AbilityKit.*
import kit.CoreFileKit.*
import ohos_app_cangjie_common_library.models.*

public interface IAvatarPickerService {
    func importLocalPhoto(uri: String): AvatarPickerResult
    func importAlbumPhoto(uri: String): AvatarPickerResult
    func cleanup(draftUri: String): Unit
}

/// Avatars are always copied into an app-private file. Local photo selection
/// and system album selection differ only in where the source image comes from.
public class AvatarPickerService <: IAvatarPickerService {
    private let context: UIAbilityContext
    private var profileStorage: IProfileStorage

    public init(context: UIAbilityContext, profileStorage: IProfileStorage) {
        this.context = context
        this.profileStorage = profileStorage
        cleanup(profileStorage.load().avatar)
    }

    public func cleanup(draftUri: String): Unit {
        let savedUri = profileStorage.load().avatar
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

    private func importedPhotoName(uri: String): String {
        try {
            let directory = context.filesDir + "/imported_photos"
            if (!FileIo.access(directory)) { return "" }
            for (name in FileIo.listFile(directory)) {
                if (name.contains("/") || name.contains("..")) { continue }
                let lower = name.toAsciiLower()
                if (!(lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png"))) {
                    continue
                }
                if (getUriFromPath(directory + "/" + name) == uri) { return name }
            }
        } catch (_: Exception) {}
        ""
    }

    private func avatarPathFor(baseName: String): String {
        let prefix = context.filesDir + "/profile_avatar_"
        var path = prefix + baseName
        var serial = 1
        while (FileIo.access(path)) {
            path = prefix + "${serial}_" + baseName
            serial += 1
        }
        path
    }

    private func copySource(sourceUri: String, destPath: String): Unit {
        let source = FileIo.open(sourceUri)
        try {
            FileIo.copyFile(source.fd, destPath)
        } finally {
            FileIo.close(source)
        }
    }

    public func importLocalPhoto(uri: String): AvatarPickerResult {
        let result = AvatarPickerResult()
        let name = importedPhotoName(uri)
        if (name.isEmpty()) {
            result.message = "请选择本机已导入的照片"
            return result
        }
        let path = avatarPathFor(name)
        try {
            copySource(uri, path)
            result.avatarUri = getUriFromPath(path)
            result.status = "success"
            result.message = "头像已选择，请点击保存个人资料"
            cleanup(result.avatarUri)
        } catch (_: Exception) {
            try { FileIo.unlink(path) } catch (_: Exception) {}
            result.message = "无法保存头像，请更换照片后重试"
        }
        result
    }

    public func importAlbumPhoto(uri: String): AvatarPickerResult {
        let result = AvatarPickerResult()
        if (uri.isEmpty() || uri.contains("..")) {
            result.message = "照片地址无效，请重新选择"
            return result
        }
        let path = avatarPathFor("album.jpg")
        try {
            copySource(uri, path)
            result.avatarUri = getUriFromPath(path)
            result.status = "success"
            result.message = "头像已选择，请点击保存个人资料"
            cleanup(result.avatarUri)
        } catch (_: Exception) {
            try { FileIo.unlink(path) } catch (_: Exception) {}
            result.message = "无法读取系统相册照片，请重新选择"
        }
        result
    }
}
