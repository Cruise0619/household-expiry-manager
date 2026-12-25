package ohos_app_cangjie_entry.views

// 页面契约用于明确 ViewLocator 可定位的独立页面职责。
// 当前移动端壳使用 Tabs 呈现这些页面，后续可无损替换为 NavPathStack。
public interface IPageContract {
    func route(): String
    func title(): String
}

public class DashboardPageContract <: IPageContract {
    public func route(): String { "dashboard" }
    public func title(): String { "医药箱概览" }
}

public class InventoryPageContract <: IPageContract {
    public func route(): String { "inventory" }
    public func title(): String { "药品清单" }
}

public class AddItemPageContract <: IPageContract {
    public func route(): String { "addItem" }
    public func title(): String { "拍照录入药品" }
}

public class ItemDetailPageContract <: IPageContract {
    public func route(): String { "detail" }
    public func title(): String { "药品详情" }
}

public class ExpiringPageContract <: IPageContract {
    public func route(): String { "expiring" }
    public func title(): String { "临期提醒" }
}

public class CategoryPageContract <: IPageContract {
    public func route(): String { "category" }
    public func title(): String { "分类管理" }
}

public class StatisticsPageContract <: IPageContract {
    public func route(): String { "statistics" }
    public func title(): String { "库存统计" }
}

public class SettingsPageContract <: IPageContract {
    public func route(): String { "settings" }
    public func title(): String { "设置" }
}
