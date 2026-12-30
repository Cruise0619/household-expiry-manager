package ohos_app_cangjie_common_library.models

/// Result of a system-album access request or a media-library photo query.
public class SystemAlbumResult {
    public var status: String = ""
    public var message: String = ""
    public var photos: Array<String> = []
}
