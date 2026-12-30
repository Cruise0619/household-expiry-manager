package ohos_app_cangjie_common_library.view_models

import std.collection.ArrayList
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.services.*

@Observed
public class SystemAlbumViewModel {
    private var systemAlbum: ISystemAlbumService
    private var contentNavigation: IContentNavigationService
    private var request: ?SystemAlbumParameter = None

    @Publish public var photos: Array<String> = []
    @Publish public var selectedPhoto: String = ""
    @Publish public var albumMessage: String = ""
    @Publish public var permissionGranted: Bool = false
    @Publish public var busy: Bool = false

    public func refresh(): Unit {
        if (busy) { return }
        selectedPhoto = ""
        photos = []
        permissionGranted = false
        albumMessage = "正在请求系统相册权限"
        busy = true
        systemAlbum.requestAccess({ access: SystemAlbumResult =>
            if (access.status != "granted") {
                busy = false
                albumMessage = access.message
            } else {
                permissionGranted = true
                albumMessage = "正在读取系统相册"
                let loaded = systemAlbum.loadPhotos()
                photos = loaded.photos
                selectedPhoto = ""
                busy = false
                if (loaded.status == "denied") {
                    permissionGranted = false
                }
                albumMessage = loaded.message
            }
        })
    }

    public func select(uri: String): Unit {
        if (!photos.contains(uri)) { return }
        selectedPhoto = if (selectedPhoto == uri) { "" } else { uri }
        albumMessage = ""
    }

    public func confirm(): Unit {
        if (selectedPhoto == "") {
            albumMessage = "请选择一张照片作为头像"
            return
        }
        if (let Some(current) <- request) {
            let selected = ArrayList<String>()
            selected.add(selectedPhoto)
            current.onSelected(selected.toArray())
        }
        contentNavigation.pop()
    }

    public func goBack(): Unit {
        contentNavigation.pop()
    }

    public func applyRequest(current: SystemAlbumParameter): Unit {
        request = current
        photos = []
        selectedPhoto = ""
        albumMessage = ""
        permissionGranted = false
        busy = false
    }
}

extend SystemAlbumViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {
        match (parameter) {
            case current: SystemAlbumParameter => applyRequest(current)
            case _ => ()
        }
    }
}
