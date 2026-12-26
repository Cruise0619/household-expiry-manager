package ohos_app_cangjie_entry.services

import kit.AbilityKit.*
import kit.ArkData.*
import kit.PerformanceAnalysisKit.Hilog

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

private func profileString(preferences: Preferences, key: String, fallback: String): String {
    let value = preferences.get(key, PreferencesValueType.StringData(fallback))
    match (value) {
        case PreferencesValueType.StringData(text) =>
            if (text.trimAscii().isEmpty()) { fallback } else { text }
        case _ => fallback
    }
}

private class ProfileStore {
    private let preferences: Preferences
    private var cached: UserProfile

    public init(context: UIAbilityContext) {
        let prefs = Preferences.getPreferences(context, PreferencesOptions("expiry_keeper_profile"))
        preferences = prefs
        cached = UserProfile(
            profileString(prefs, "nickname", "安心生活家"),
            profileString(prefs, "gender", "保密"),
            profileString(prefs, "height", ""),
            profileString(prefs, "weight", ""),
            profileString(prefs, "avatar", "🏡"))
    }

    public func load(): UserProfile {
        UserProfile(cached.nickname, cached.gender, cached.height, cached.weight, cached.avatar)
    }

    private func write(profile: UserProfile): Unit {
            preferences.put("nickname", PreferencesValueType.StringData(profile.nickname))
            preferences.put("gender", PreferencesValueType.StringData(profile.gender))
            preferences.put("height", PreferencesValueType.StringData(profile.height))
            preferences.put("weight", PreferencesValueType.StringData(profile.weight))
            preferences.put("avatar", PreferencesValueType.StringData(profile.avatar))
            preferences.flush()
    }

    public func save(profile: UserProfile): Bool {
        try {
            write(profile)
            cached = UserProfile(profile.nickname, profile.gender, profile.height, profile.weight, profile.avatar)
            true
        } catch (e: Exception) {
            // Preferences.put mutates its process cache before flush. Restore
            // the last committed profile so a later flush cannot persist a
            // partially saved edit after the UI has reported failure.
            try {
                write(cached)
            } catch (rollbackError: Exception) {
                Hilog.error(0, "ExpiryKeeper", "恢复个人资料失败: ${rollbackError.message}")
            }
            Hilog.error(0, "ExpiryKeeper", "保存个人资料失败: ${e.message}")
            false
        }
    }
}

private var profileStore: ?ProfileStore = None
private var profileStoreErrorMessage: String = ""

public func initializeProfileStore(context: UIAbilityContext): Unit {
    try {
        profileStore = ProfileStore(context)
        profileStoreErrorMessage = ""
    } catch (e: Exception) {
        profileStore = None
        profileStoreErrorMessage = "个人资料存储暂时不可用"
        Hilog.error(0, "ExpiryKeeper", "初始化个人资料存储失败: ${e.message}")
    }
}

public func currentProfile(): UserProfile {
    if (let Some(store) <- profileStore) {
        return store.load()
    }
    UserProfile()
}

public func saveCurrentProfile(profile: UserProfile): Bool {
    if (let Some(store) <- profileStore) {
        let saved = store.save(profile)
        profileStoreErrorMessage = if (saved) { "" } else { "个人资料保存失败，请重试" }
        return saved
    }
    false
}

public func profileStorageError(): String { profileStoreErrorMessage }
