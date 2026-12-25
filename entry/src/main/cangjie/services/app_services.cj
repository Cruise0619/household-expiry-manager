package ohos_app_cangjie_entry.services

import std.collection.ArrayList

public interface INavigationService {
    func navigate(route: String): Unit
    func goBack(): Unit
    func currentRoute(): String
}

public interface IReminderService {
    func reminderSummary(urgentCount: Int64): String
}

public interface IStatisticsService {
    func safeSummary(total: Int64, urgent: Int64): String
}

public interface IBackupService {
    func exportSummary(total: Int64): String
}

public interface IViewLocator {
    func titleFor(route: String): String
}

public class NavigationRoutes {
    public func dashboard(): String { "dashboard" }
    public func inventory(): String { "inventory" }
    public func addItem(): String { "addItem" }
    public func detail(): String { "detail" }
    public func expiring(): String { "expiring" }
    public func statistics(): String { "statistics" }
    public func settings(): String { "settings" }
}

public class ViewLocator <: IViewLocator {
    public func titleFor(route: String): String {
        if (route == "dashboard") { return "医药箱概览" }
        if (route == "inventory") { return "药品清单" }
        if (route == "addItem") { return "拍照录入" }
        if (route == "detail") { return "药品详情" }
        if (route == "expiring") { return "临期提醒" }
        if (route == "statistics") { return "库存统计" }
        "设置"
    }
}

public class MemoryNavigationService <: INavigationService {
    private let routes: ArrayList<String> = ArrayList<String>(["dashboard"])
    public func navigate(route: String): Unit { routes.add(route) }
    public func goBack(): Unit {
        if (routes.size > 1) { routes.remove(at: routes.size - 1) }
    }
    public func currentRoute(): String { routes[routes.size - 1] }
}

public class ReminderService <: IReminderService {
    public func reminderSummary(urgentCount: Int64): String {
        "今日有 ${urgentCount} 件药品需要关注"
    }
}

public class StatisticsService <: IStatisticsService {
    public func safeSummary(total: Int64, urgent: Int64): String {
        "${total - urgent}/${total} 安全"
    }
}

public class BackupService <: IBackupService {
    public func exportSummary(total: Int64): String {
        "已准备 ${total} 条家庭药品数据"
    }
}
