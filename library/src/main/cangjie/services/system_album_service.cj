package ohos_app_cangjie_common_library.services

import std.collection.ArrayList
import kit.AbilityKit.*
import kit.ArkData.*
import kit.MediaLibraryKit.*
import ohos.business_exception.BusinessException
import ohos.security.permission_request_result.PermissionRequestResult
import ohos_app_cangjie_common_library.models.*

public interface ISystemAlbumService {
    func requestAccess(callback: (SystemAlbumResult) -> Unit): Unit
    func loadPhotos(): SystemAlbumResult
}

/// Reads user pictures from the system media library after asking for the
/// photo permission. No image data leaves the device during avatar selection.
public class SystemAlbumService <: ISystemAlbumService {
    private let context: UIAbilityContext
    private let maxPhotos: Int64 = 60

    public init(context: UIAbilityContext) {
        this.context = context
    }

    public func requestAccess(callback: (SystemAlbumResult) -> Unit): Unit {
        let result = SystemAlbumResult()
        try {
            let manager = AbilityAccessCtrl.createAtManager()
            manager.requestPermissionsFromUser(context, ["ohos.permission.READ_IMAGEVIDEO"],
                { err: ?BusinessException, data: ?PermissionRequestResult =>
                    if (let Some(error) <- err) {
                        result.status = "failed"
                        result.message = "无法申请相册权限（${error.code}），请稍后重试"
                    } else if (let Some(payload) <- data) {
                        var granted = false
                        if (payload.authResults.size > 0 && payload.authResults[0] == 0) {
                            granted = true
                        }
                        result.status = if (granted) { "granted" } else { "denied" }
                        result.message = if (granted) {
                            "已允许访问系统相册"
                        } else {
                            "未允许访问系统相册；请在系统设置中为应用开启照片权限"
                        }
                    } else {
                        result.status = "failed"
                        result.message = "未收到相册授权结果"
                    }
                    callback(result)
                })
        } catch (e: Exception) {
            result.status = "failed"
            result.message = "无法申请相册权限：${e.message}"
            callback(result)
        }
    }

    public func loadPhotos(): SystemAlbumResult {
        let result = SystemAlbumResult()
        try {
            let helper = getPhotoAccessHelper(context)
            let resultSet = helper.getAssets(FetchOptions([], DataSharePredicates()))
            try {
                let assets = resultSet.getAllObjects()
                let uris = ArrayList<String>()
                for (asset in assets) {
                    if (uris.size >= maxPhotos) { break }
                    if (asset.photoType == PhotoType.Image && asset.uri != "") {
                        uris.add(asset.uri)
                    }
                }
                result.photos = uris.toArray()
                result.status = if (result.photos.size > 0) { "success" } else { "empty" }
                result.message = if (result.photos.size > 0) {
                    "已从系统相册读取 ${result.photos.size} 张照片"
                } else {
                    "系统相册中没有可选照片"
                }
            } finally {
                try { resultSet.close() } catch (_: Exception) {}
            }
        } catch (e: BusinessException) {
            if (e.code == 201) {
                result.status = "denied"
                result.message = "没有读取系统相册的权限，请允许后重试"
            } else {
                result.status = "failed"
                result.message = "读取系统相册失败（${e.code}）"
            }
        } catch (_: Exception) {
            result.status = "failed"
            result.message = "读取系统相册失败，请稍后重试"
        }
        result
    }
}
