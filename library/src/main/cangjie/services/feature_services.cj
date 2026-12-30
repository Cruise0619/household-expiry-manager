package ohos_app_cangjie_common_library.services

public interface IItemValidationService {
    func validateItem(name: String, category: String, quantity: String, expiryDate: String,
        productionDate: String): String
}

public interface ISearchService {
    func matches(name: String, keyword: String): Bool
}

public interface ICategoryService {
    func defaultCategory(): String
}

public class ItemValidationService <: IItemValidationService {
    public func validateItem(name: String, category: String, quantity: String, expiryDate: String,
        productionDate: String): String {
        ItemRules().validationMessage(name, category, quantity, expiryDate, productionDate: productionDate)
    }
}

public class SearchService <: ISearchService {
    public func matches(name: String, keyword: String): Bool {
        keyword == "" || name.contains(keyword)
    }
}

public class CategoryService <: ICategoryService {
    public func defaultCategory(): String { "其他药品" }
}

