package ohos_app_cangjie_entry.view_models

import std.collection.ArrayList
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.models.*
import ohos_app_cangjie_entry.repositories.*
import ohos_app_cangjie_entry.services.*

private func initialUrgentCount(): Int64 {
    var count: Int64 = 0
    for (item in currentItemRepository().listAll()) {
        if (item.status != "状态良好") {
            count = count + 1
        }
    }
    count
}

private func initialSafeCount(): Int64 {
    var count: Int64 = 0
    for (item in currentItemRepository().listAll()) {
        if (item.status == "状态良好") {
            count = count + 1
        }
    }
    count
}

public interface IViewModelParameter {
    func setParameter(parameter: String): Unit
}

@Observed
public class HomeViewModel {
    private let repository: IItemRepository = currentItemRepository()

    @Publish
    public var items: ObservedArrayList<HouseholdItem> =
        ObservedArrayList<HouseholdItem>(currentItemRepository().listAll())

    @Publish
    public var totalCount: Int64 = currentItemRepository().listAll().size
    @Publish
    public var urgentCount: Int64 = initialUrgentCount()
    @Publish
    public var scannedCount: Int64 = 0
    @Publish
    public var medicineCount: Int64 = currentItemRepository().listAll().size
    @Publish
    public var safeCount: Int64 = initialSafeCount()
    @Publish
    public var selectedCategory: String = "全部"
    @Publish
    public var itemName: String = ""
    @Publish
    public var category: String = "感冒用药"
    @Publish
    public var expiryDate: String = "2026-10-27"
    @Publish
    public var expiryStatus: String = "7 天后到期"
    @Publish
    public var quantity: String = "1 盒"
    @Publish
    public var photoState: String = "尚未拍摄药盒照片"
    @Publish
    public var photoReady: Bool = false
    @Publish
    public var saveMessage: String = ""
    @Publish
    public var nickname: String = "安心生活家"
    @Publish
    public var gender: String = "保密"
    @Publish
    public var avatarSymbol: String = "🏡"
    @Publish
    public var profileMessage: String = ""

    private func refreshCounts(): Unit {
        var total: Int64 = 0
        var urgent: Int64 = 0
        var safe: Int64 = 0
        var index: Int64 = 0
        while (index < items.size) {
            let item = items[index]
            total = total + 1
            if (item.status == "状态良好") {
                safe = safe + 1
            } else {
                urgent = urgent + 1
            }
            index = index + 1
        }
        totalCount = total
        urgentCount = urgent
        safeCount = safe
        medicineCount = total
    }

    private func nextItemId(): Int64 {
        var maxId: Int64 = 0
        var index: Int64 = 0
        while (index < items.size) {
            let item = items[index]
            if (item.id > maxId) {
                maxId = item.id
            }
            index = index + 1
        }
        maxId + 1
    }

    public func setParameter(parameter: String): Unit {
        selectedCategory = parameter
    }

    public func chooseCategory(value: String): Unit {
        selectedCategory = value
    }

    public func deleteItem(index: Int64): Unit {
        if (index >= 0 && index < items.size) {
            let target = items[index]
            if (!repository.remove(target.id)) {
                saveMessage = "移除失败，请重试"
                return
            }
            items.remove(index)
            refreshCounts()
            saveMessage = "药品已移除"
        }
    }

    public func saveItem(): Unit {
        if (itemName == "") {
            saveMessage = "请先拍照识别或填写药品名称"
            return
        }
        let item = HouseholdItem(nextItemId(), itemName, category, quantity, expiryDate, expiryStatus)
        if (!repository.insert(item)) {
            saveMessage = "保存失败，请重试"
            return
        }
        items.append(item)
        refreshCounts()
        saveMessage = "已保存：${itemName}"
        itemName = ""
        photoReady = false
        photoState = "尚未拍摄药盒照片"
    }

    public func recognizeMedicinePhoto(): Unit {
        photoState = "识别完成，请核对药品信息"
        photoReady = true
        scannedCount = scannedCount + 1
        itemName = "布洛芬缓释胶囊"
        category = "退烧止痛"
        quantity = "1 盒"
        expiryDate = "2027-08-31"
        expiryStatus = "状态良好"
        saveMessage = "已从药盒照片提取名称、规格与有效期"
    }

    public func chooseGender(value: String): Unit {
        gender = value
    }

    public func uploadAvatar(value: String): Unit {
        avatarSymbol = value
        profileMessage = "头像已更新"
    }

    public func saveProfile(): Unit {
        if (nickname == "") {
            profileMessage = "请输入昵称"
            return
        }
        profileMessage = "个人资料已保存"
    }
}
