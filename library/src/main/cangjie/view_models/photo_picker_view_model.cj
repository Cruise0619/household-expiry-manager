package ohos_app_cangjie_common_library.view_models

import std.collection.ArrayList
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.services.*

@Observed
public class PhotoPickerViewModel {
    private var captureService: IMedicineCaptureService
    private var contentNavigation: IContentNavigationService
    private var request: ?PhotoPickerParameter = None

    @Publish public var localPhotos: Array<String> = []
    @Publish public var selectedLocalPhotos: Array<String> = []
    @Publish public var localPhotoMessage: String = ""
    @Publish public var avatarMode: Bool = false

    public func refreshPhotos(): Unit {
        selectedLocalPhotos = []
        localPhotoMessage = ""
        try {
            localPhotos = captureService.localPhotos()
        } catch (_: Exception) {
            localPhotos = []
            localPhotoMessage = "无法读取本地照片，请重新导入后刷新"
        }
    }

    public func toggle(uri: String): Unit {
        if (!localPhotos.contains(uri)) { return }
        localPhotoMessage = ""
        let next = ArrayList<String>()
        if (avatarMode) {
            if (!selectedLocalPhotos.contains(uri)) { next.add(uri) }
            selectedLocalPhotos = next.toArray()
            return
        }
        var found = false
        for (item in selectedLocalPhotos) {
            if (item == uri) { found = true } else { next.add(item) }
        }
        if (!found) { next.add(uri) }
        selectedLocalPhotos = next.toArray()
    }

    public func confirm(): Unit {
        if (selectedLocalPhotos.size == 0) {
            localPhotoMessage = if (avatarMode) { "请选择一张照片作为头像" } else { "请至少选择一张照片" }
            return
        }
        if (let Some(current) <- request) {
            current.onSelected(selectedLocalPhotos)
        }
        contentNavigation.pop()
    }

    public func goBack(): Unit {
        contentNavigation.pop()
    }

    public func applyRequest(current: PhotoPickerParameter): Unit {
        request = current
        avatarMode = current.singleSelect
        refreshPhotos()
    }
}

extend PhotoPickerViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {
        match (parameter) {
            case current: PhotoPickerParameter => applyRequest(current)
            case _ => ()
        }
    }
}
