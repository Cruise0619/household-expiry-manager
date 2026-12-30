package ohos_app_cangjie_common_library.services

import kit.AbilityKit.*
import kit.ArkData.*
import kit.PerformanceAnalysisKit.Hilog
import ohos_app_cangjie_common_library.models.*

public interface IProfileStorage {
    func load(): UserProfile
    func save(profile: UserProfile): Bool
    func lastError(): String
}

private func profileString(preferences: Preferences, key: String, fallback: String): String {
    let value = preferences.get(key, PreferencesValueType.StringData(fallback))
    match (value) {
        case PreferencesValueType.StringData(text) =>
            if (text.trimAscii().isEmpty()) { fallback } else { text }
        case _ => fallback
    }
}

/// Injectable local persistence adapter for the user's profile.
public class ProfileStore <: IProfileStorage {
    private let preferences: Preferences
    private var cached: UserProfile
    private var errorMessage: String = ""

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

    public func lastError(): String { errorMessage }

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
            errorMessage = ""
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
            errorMessage = "个人资料保存失败，请重试"
            Hilog.error(0, "ExpiryKeeper", "保存个人资料失败: ${e.message}")
            false
        }
    }
}

/// Keeps the profile UI usable when preferences cannot be opened.
public class UnavailableProfileStorage <: IProfileStorage {
    private let reason: String

    public init(reason!: String = "个人资料存储暂时不可用") {
        this.reason = reason
    }

    public func load(): UserProfile { UserProfile() }
    public func save(profile: UserProfile): Bool { false }
    public func lastError(): String { reason }
}
