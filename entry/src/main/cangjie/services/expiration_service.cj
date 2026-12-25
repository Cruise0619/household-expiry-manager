package ohos_app_cangjie_entry.services

public interface IExpirationService {
    func statusLabel(remainingDays: Int64): String
}

public class ExpirationService <: IExpirationService {
    public func statusLabel(remainingDays: Int64): String {
        if (remainingDays < 0) {
            "已过期"
        } else if (remainingDays <= 7) {
            "临期"
        } else {
            "正常"
        }
    }
}
