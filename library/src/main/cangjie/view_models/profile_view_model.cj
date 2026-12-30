package ohos_app_cangjie_common_library.view_models

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.services.*

@Observed
public class ProfileViewModel {
    private var profileStorage: IProfileStorage
    private var avatarPicker: IAvatarPickerService
    private var contentNavigation: IContentNavigationService

    @Publish public var nickname: String = "安心生活家"
    @Publish public var gender: String = "保密"
    @Publish public var height: String = ""
    @Publish public var weight: String = ""
    @Publish public var avatarSymbol: String = "🏡"
    @Publish public var profileMessage: String = ""

    public func loadProfile(): Unit {
        let saved = profileStorage.load()
        nickname = saved.nickname
        gender = saved.gender
        height = saved.height
        weight = saved.weight
        avatarSymbol = saved.avatar
    }

    public func chooseProfileAvatar(value: String): Unit {
        avatarSymbol = value
        profileMessage = ""
    }

    public func chooseProfilePhoto(): Unit {
        profileMessage = ""
        contentNavigation.push(ContentRoutes.photoPicker, PhotoPickerParameter(
            onSelected: { uris: Array<String> =>
                if (uris.size > 0) {
                    let result = avatarPicker.importLocalPhoto(uris[0])
                    if (result.status == "success") {
                        avatarSymbol = result.avatarUri
                        profileMessage = result.message
                    } else {
                        profileMessage = result.message
                    }
                }
            },
            singleSelect: true))
    }

    public func chooseSystemAlbumAvatar(): Unit {
        profileMessage = ""
        contentNavigation.push(ContentRoutes.systemAlbum, SystemAlbumParameter(
            onSelected: { uris: Array<String> =>
                if (uris.size > 0) {
                    let result = avatarPicker.importAlbumPhoto(uris[0])
                    if (result.status == "success") {
                        avatarSymbol = result.avatarUri
                        profileMessage = result.message
                    } else {
                        profileMessage = result.message
                    }
                }
            }))
    }

    public func hasCustomAvatar(): Bool { avatarSymbol.startsWith("file://") }

    public func chooseProfileGender(value: String): Unit {
        gender = value
        profileMessage = ""
    }

    public func profileSummary(): String {
        var summary = gender
        if (height.trimAscii() != "") { summary = summary + " · 身高 ${height.trimAscii()} cm" }
        if (weight.trimAscii() != "") { summary = summary + " · 体重 ${weight.trimAscii()} kg" }
        summary
    }

    private func validMeasurement(value: String, min: Int64, max: Int64): Bool {
        let text = value.trimAscii()
        if (text.isEmpty()) { return true }
        if (text.size > 6) { return false }
        var digits = false
        var seenDot = false
        var whole: Int64 = 0
        var fractional: Int64 = 0
        var fractionDigits: Int64 = 0
        for (byte in text.toArray()) {
            if (byte >= 48 && byte <= 57) {
                let digit = Int64(byte - 48)
                if (seenDot) {
                    if (fractionDigits >= 1) { return false }
                    fractional = digit
                    fractionDigits += 1
                } else {
                    whole = whole * 10 + digit
                }
                digits = true
            } else if (byte == 46 && !seenDot && digits) {
                seenDot = true
            } else {
                return false
            }
        }
        if (!digits || (seenDot && fractionDigits == 0)) { return false }
        let tenths = whole * 10 + fractional
        tenths >= min * 10 && tenths <= max * 10
    }

    public func saveProfile(): Unit {
        let name = nickname.trimAscii()
        if (name.isEmpty()) {
            profileMessage = "请输入昵称"
            return
        }
        if (name.toRuneArray().size > 24) {
            profileMessage = "昵称请控制在 24 个字以内"
            return
        }
        if (!validMeasurement(height, 50, 250)) {
            profileMessage = "请输入有效身高（50–250 cm，可保留 1 位小数）"
            return
        }
        if (!validMeasurement(weight, 2, 500)) {
            profileMessage = "请输入有效体重（2–500 kg，可保留 1 位小数）"
            return
        }
        nickname = name
        height = height.trimAscii()
        weight = weight.trimAscii()
        if (profileStorage.save(UserProfile(name, gender, height, weight, avatarSymbol))) {
            avatarPicker.cleanup(avatarSymbol)
            profileMessage = "个人资料已保存"
        } else {
            let reason = profileStorage.lastError()
            profileMessage = if (reason != "") { reason } else { "个人资料保存失败，请稍后重试" }
        }
    }

    public func goBack(): Unit {
        contentNavigation.pop()
    }
}

extend ProfileViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {
        match (parameter) {
            case _: EmptyParameter =>
                loadProfile()
                profileMessage = ""
            case _ => ()
        }
    }
}
