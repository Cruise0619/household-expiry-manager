package ohos_app_cangjie_entry.services

public interface IItemValidationService {
    func validateName(name: String): String
}

public interface ISearchService {
    func matches(name: String, keyword: String): Bool
}

public interface ICategoryService {
    func defaultCategory(): String
}

public interface ISettingsService {
    func reminderDays(): Int64
}

public class ItemValidationService <: IItemValidationService {
    public func validateName(name: String): String {
        if (name == "") { return "请拍照识别或输入药品名称" }
        ""
    }
}

public class SearchService <: ISearchService {
    public func matches(name: String, keyword: String): Bool {
        keyword == "" || name == keyword
    }
}

public class CategoryService <: ICategoryService {
    public func defaultCategory(): String { "感冒用药" }
}

public class SettingsService <: ISettingsService {
    public func reminderDays(): Int64 { 7 }
}
