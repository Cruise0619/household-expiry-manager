package ohos_app_cangjie_common_library.models

public class UserProfile {
    public var nickname: String
    public var gender: String
    public var height: String
    public var weight: String
    public var avatar: String

    public init() {
        nickname = "安心生活家"
        gender = "保密"
        height = ""
        weight = ""
        avatar = "🏡"
    }

    public init(nickname: String, gender: String, height: String, weight: String, avatar: String) {
        this.nickname = nickname
        this.gender = gender
        this.height = height
        this.weight = weight
        this.avatar = avatar
    }
}
