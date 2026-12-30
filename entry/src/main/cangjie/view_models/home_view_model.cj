package ohos_app_cangjie_entry.view_models

import std.collection.ArrayList
import std.time.DateTime
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.models.*
import ohos_app_cangjie_entry.repositories.*
import ohos_app_cangjie_entry.services.*

private let formCategoryValues: Array<String> = ["感冒用药", "退烧止痛", "外用药", "医疗用品", "其他药品"]
private let defaultQuantityAmounts: Array<String> = [
    "0.5", "1", "2", "3", "4", "5", "6", "8", "10", "12", "15", "20", "30", "50", "100"
]
private let defaultQuantityUnits: Array<String> = [
    "盒", "瓶", "袋", "片", "支", "包", "粒", "板", "毫升", "克", "贴", "卷"
]

private func withChoice(values: Array<String>, value: String): Array<String> {
    var index = 0
    while (index < values.size) {
        if (values[index] == value) { return values }
        index += 1
    }
    let expanded = ArrayList<String>()
    for (item in values) { expanded.add(item) }
    expanded.add(value)
    expanded.toArray()
}

private func choiceIndex(values: Array<String>, value: String): UInt32 {
    var index = 0
    while (index < values.size) {
        if (values[index] == value) { return UInt32(index) }
        index += 1
    }
    UInt32(0)
}

@Observed
public class HomeViewModel {
    private let repository: IItemRepository = currentItemRepository()
    private let expiration = ExpirationService()

    @Publish public var items: ObservedArrayList<HouseholdItem> = ObservedArrayList<HouseholdItem>()
    @Publish public var totalCount: Int64 = 0
    @Publish public var urgentCount: Int64 = 0
    @Publish public var safeCount: Int64 = 0
    @Publish public var expiredCount: Int64 = 0
    @Publish public var expiringCount: Int64 = 0
    @Publish public var invalidDateCount: Int64 = 0
    @Publish public var filteredCount: Int64 = 0
    @Publish public var todayText: String = ExpirationService().today()
    @Publish public var selectedCategory: String = "全部"
    @Publish public var selectedStatus: String = "全部"
    @Publish public var searchText: String = ""
    @Publish public var itemName: String = ""
    @Publish public var category: String = "其他药品"
    @Publish public var quantity: String = "1 盒"
    @Publish public var productionDate: String = ""
    @Publish public var expiryDate: String = ""
    @Publish public var quantityAmount: String = "1"
    @Publish public var quantityUnit: String = "盒"
    @Publish public var amountOptions: Array<String> = [
        "0.5", "1", "2", "3", "4", "5", "6", "8", "10", "12", "15", "20", "30", "50", "100"
    ]
    @Publish public var unitOptions: Array<String> = [
        "盒", "瓶", "袋", "片", "支", "包", "粒", "板", "毫升", "克", "贴", "卷"
    ]
    @Publish public var saveMessage: String = ""
    @Publish public var storageMessage: String = ""
    @Publish public var editingId: Int64 = -1
    @Publish public var pendingDeleteId: Int64 = -1
    @Publish public var isBusy: Bool = false
    @Publish public var captureBusy: Bool = false
    @Publish public var localPhotoPickerOpen: Bool = false
    @Publish public var localPhotos: Array<String> = []
    @Publish public var selectedLocalPhoto: String = ""
    @Publish public var localPhotoMessage: String = ""
    @Publish public var photoState: String = "拍清药品名称与有效期，也可以直接手动录入"
    @Publish public var photoReady: Bool = false
    @Publish public var photoUri: String = ""
    @Publish public var recognitionText: String = ""
    @Publish public var recognitionWarning: String = ""
    @Publish public var recognitionConfirmed: Bool = false
    @Publish public var hasRecognitionDraft: Bool = false
    @Publish public var settingsDetail: String = ""
    @Publish public var refreshMessage: String = ""
    @Publish public var nickname: String = currentProfile().nickname
    @Publish public var gender: String = currentProfile().gender
    @Publish public var height: String = currentProfile().height
    @Publish public var weight: String = currentProfile().weight
    @Publish public var avatarSymbol: String = currentProfile().avatar
    @Publish public var profileMessage: String = ""
    @Publish public var avatarBusy: Bool = false

    public func refreshItems(): Unit {
        todayText = expiration.today()
        if (!repository.isAvailable()) {
            storageMessage = repository.lastError()
            return
        }
        let loaded = repository.listAll()
        if (repository.lastError() != "") {
            storageMessage = repository.lastError()
            return
        }
        storageMessage = ""
        items = ObservedArrayList<HouseholdItem>(loaded)
        totalCount = items.size
        safeCount = 0
        expiredCount = 0
        expiringCount = 0
        invalidDateCount = 0
        for (item in loaded) {
            if (let Some(days) <- expiration.remainingDays(item.expiryDate, todayText)) {
                if (days < 0) { expiredCount += 1 }
                else if (days <= 7) { expiringCount += 1 }
                else { safeCount += 1 }
            } else { invalidDateCount += 1 }
        }
        urgentCount = expiredCount + expiringCount + invalidDateCount
        refreshFilterCount()
    }

    public func matchesFilter(item: HouseholdItem): Bool {
        let keyword = searchText.trimAscii()
        let categoryMatches = selectedCategory == "全部" || selectedCategory == item.category
        let textMatches = keyword == "" || item.name.contains(keyword) || item.category.contains(keyword)
        let status = expiration.statusForDate(item.expiryDate, todayText)
        let statusMatches = selectedStatus == "全部" ||
            (selectedStatus == "需处理" && status != "状态良好") ||
            (selectedStatus == "正常" && status == "状态良好") ||
            (selectedStatus == "已过期" && status == "已过期")
        categoryMatches && textMatches && statusMatches
    }

    public func refreshFilterCount(): Unit {
        var count: Int64 = 0
        var index: Int64 = 0
        while (index < items.size) {
            if (matchesFilter(items[index])) { count += 1 }
            index += 1
        }
        filteredCount = count
    }

    public func chooseCategory(value: String): Unit {
        selectedCategory = value
        refreshFilterCount()
    }

    public func chooseStatus(value: String): Unit {
        selectedStatus = value
        refreshFilterCount()
    }

    public func search(value: String): Unit {
        searchText = value
        refreshFilterCount()
    }

    public func chooseFormCategory(value: String): Unit {
        category = value
        confirmRecognition(false)
    }

    public func formCategoryOptions(): Array<String> { formCategoryValues }

    public func categoryIndex(): UInt32 { choiceIndex(formCategoryValues, category) }

    public func chooseExpiryDate(year: Int64, month: Int64, day: Int64): Unit {
        let normalized = expiration.normalizeDate("${year}-${month}-${day}")
        if (normalized != "") { expiryDate = normalized }
        confirmRecognition(false)
    }

    public func enterExpiryDate(value: String): Unit {
        expiryDate = value
        confirmRecognition(false)
    }

    public func expiryDateTime(): DateTime { expiration.dateTimeFor(expiryDate) }

    public func chooseQuantityAmount(value: String): Unit {
        quantityAmount = value
        quantity = "${value} ${quantityUnit}"
        confirmRecognition(false)
    }

    public func chooseQuantityUnit(value: String): Unit {
        quantityUnit = value
        quantity = "${quantityAmount} ${value}"
        confirmRecognition(false)
    }

    public func amountIndex(): UInt32 { choiceIndex(amountOptions, quantityAmount) }

    public func unitIndex(): UInt32 { choiceIndex(unitOptions, quantityUnit) }

    private func configureQuantity(value: String): Unit {
        let text = value.trimAscii()
        if (text.isEmpty()) {
            quantityAmount = "1"
            quantityUnit = "盒"
            quantity = "1 盒"
            amountOptions = defaultQuantityAmounts
            unitOptions = defaultQuantityUnits
            return
        }
        let bytes = text.toArray()
        var index: Int64 = 0
        var seenDot = false
        var digits = false
        while (index < bytes.size) {
            let byte = bytes[index]
            if (byte >= 48 && byte <= 57) {
                digits = true
                index += 1
            } else if (byte == 46 && digits && !seenDot) {
                seenDot = true
                index += 1
            } else {
                break
            }
        }
        var amount = if (index > 0) { text[0..index].trimAscii() } else { "" }
        var unit = text[if (index > 0) { index } else { 0 }..text.size].trimAscii()
        if (amount.isEmpty() || !digits) { amount = "1" }
        if (unit.isEmpty()) { unit = "盒" }
        quantityAmount = amount
        quantityUnit = unit
        quantity = "${amount} ${unit}"
        amountOptions = withChoice(defaultQuantityAmounts, amount)
        unitOptions = withChoice(defaultQuantityUnits, unit)
    }

    public func openSettingsDetail(value: String): Unit {
        settingsDetail = value
        profileMessage = ""
        refreshMessage = ""
    }

    public func closeSettingsDetail(): Unit {
        settingsDetail = ""
        profileMessage = ""
        let saved = currentProfile()
        nickname = saved.nickname
        gender = saved.gender
        height = saved.height
        weight = saved.weight
        avatarSymbol = saved.avatar
        cleanupProfileAvatars(saved.avatar)
    }

    public func chooseProfileAvatar(value: String): Unit {
        avatarSymbol = value
        profileMessage = ""
    }

    public func chooseProfilePhoto(): Unit {
        if (avatarBusy) { return }
        avatarBusy = true
        profileMessage = "请选择一张照片作为头像"
        pickAvatarFromGallery({ result =>
            avatarBusy = false
            if (result.status == "success") {
                avatarSymbol = result.avatarUri
                profileMessage = result.message
            } else if (result.status == "cancelled") {
                profileMessage = "已取消选择头像"
            } else {
                profileMessage = result.message
            }
        })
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
        if (saveCurrentProfile(UserProfile(name, gender, height, weight, avatarSymbol))) {
            cleanupProfileAvatars(avatarSymbol)
            profileMessage = "个人资料已保存"
        } else {
            let reason = profileStorageError()
            profileMessage = if (reason != "") { reason } else { "个人资料保存失败，请稍后重试" }
        }
    }

    public func refreshData(): Unit {
        refreshItems()
        refreshMessage = if (storageMessage != "") {
            storageMessage
        } else {
            "已刷新，共 ${totalCount} 条记录"
        }
    }

    private func resetRecognition(): Unit {
        releaseMedicinePreview()
        photoState = "拍清药品名称与有效期，也可以直接手动录入"
        photoReady = false
        photoUri = ""
        recognitionText = ""
        recognitionWarning = ""
        hasRecognitionDraft = false
        recognitionConfirmed = false
    }

    public func startNewItem(): Unit {
        if (captureBusy || isBusy) { return }
        editingId = -1
        itemName = ""
        category = "其他药品"
        quantity = "1 盒"
        quantityAmount = "1"
        quantityUnit = "盒"
        amountOptions = defaultQuantityAmounts
        unitOptions = defaultQuantityUnits
        productionDate = ""
        expiryDate = ""
        saveMessage = ""
        resetRecognition()
    }

    public func cancelEdit(): Unit { startNewItem() }

    public func beginEdit(index: Int64): Unit {
        if (captureBusy || isBusy || index < 0 || index >= items.size) { return }
        let item = items[index]
        editingId = item.id
        itemName = item.name
        category = item.category
        configureQuantity(item.quantity)
        expiryDate = item.expiryDate
        productionDate = item.productionDate
        saveMessage = ""
        resetRecognition()
    }

    public func requestDelete(index: Int64): Unit {
        if (index >= 0 && index < items.size && !isBusy) { pendingDeleteId = items[index].id }
    }

    public func cancelDelete(): Unit { pendingDeleteId = -1 }

    public func confirmDelete(): Unit {
        if (pendingDeleteId < 0 || isBusy || captureBusy) { return }
        isBusy = true
        let id = pendingDeleteId
        if (repository.remove(id)) {
            if (editingId == id) {
                editingId = -1
                itemName = ""
                productionDate = ""
                expiryDate = ""
                category = "其他药品"
                quantity = "1 盒"
                quantityAmount = "1"
                quantityUnit = "盒"
                amountOptions = defaultQuantityAmounts
                unitOptions = defaultQuantityUnits
                resetRecognition()
            }
            pendingDeleteId = -1
            saveMessage = "药品已移除"
            refreshItems()
        } else {
            storageMessage = repository.lastError()
            saveMessage = "移除失败，药品仍保留在清单中"
        }
        isBusy = false
    }

    private func nextItemId(): Int64 {
        var maxId: Int64 = 0
        var index: Int64 = 0
        while (index < items.size) {
            if (items[index].id > maxId) { maxId = items[index].id }
            index += 1
        }
        maxId + 1
    }

    public func saveItem(): Unit {
        if (isBusy || captureBusy) { return }
        if (!repository.isAvailable() || storageMessage != "") {
            saveMessage = "本机存储暂不可用，请刷新或重启应用后再保存"
            return
        }
        let error = ItemRules().validationMessage(itemName, category, quantity, expiryDate, productionDate: productionDate)
        if (error != "") { saveMessage = error; return }
        if (hasRecognitionDraft && !recognitionConfirmed) {
            saveMessage = "请先对照药盒核对名称、生产日期、有效期和数量，并确认识别结果"
            return
        }
        isBusy = true
        let name = itemName.trimAscii()
        let date = expiration.normalizeDate(expiryDate)
        let id = if (editingId >= 0) { editingId } else { nextItemId() }
        let item = HouseholdItem(id, name, category.trimAscii(), quantity.trimAscii(), date,
            expiration.statusForDate(date, expiration.today()), productionDate: expiration.normalizeDate(productionDate))
        let saved = if (editingId >= 0) { repository.update(item) } else { repository.insert(item) }
        if (saved) {
            let updated = editingId >= 0
            isBusy = false
            startNewItem()
            saveMessage = if (updated) { "已更新：${name}" } else { "已加入医药箱：${name}" }
            refreshItems()
        } else {
            storageMessage = repository.lastError()
            saveMessage = "保存失败，填写内容已保留，请刷新后重试"
            isBusy = false
        }
    }

    public func confirmRecognition(value: Bool): Unit { recognitionConfirmed = value }
    public func recognizeMedicinePhoto(): Unit { openLocalPhotos() }
    public func chooseMedicinePhoto(): Unit { openLocalPhotos() }

    public func openLocalPhotos(): Unit {
        if (captureBusy) { return }
        selectedLocalPhoto = ""
        localPhotoMessage = ""
        localPhotoPickerOpen = true
        try { localPhotos = localMedicinePhotos() } catch (_: Exception) {
            localPhotos = []
            localPhotoMessage = "无法读取本地照片，请重新导入后刷新"
        }
    }

    public func useLocalPhoto(): Unit {
        if (captureBusy || selectedLocalPhoto == "") { return }
        let selected = selectedLocalPhoto
        localPhotoPickerOpen = false
        captureBusy = true
        photoUri = selected
        photoReady = true
        itemName = ""
        productionDate = ""
        expiryDate = ""
        recognitionText = ""
        recognitionWarning = ""
        recognitionConfirmed = false
        hasRecognitionDraft = false
        photoState = "正在通过电脑服务上传所选照片至 DeepSeek 并识别…"
        try {
            recognizeLocalMedicinePhoto(selected, { result =>
                captureBusy = false
                photoState = result.message
                if (result.status == "success") {
                    // Preserve anything the user entered while the network request ran.
                    if (itemName == "") { itemName = result.name }
                    if (productionDate == "") { productionDate = result.productionDate }
                    if (expiryDate == "") { expiryDate = result.expiryDate }
                    recognitionText = result.rawText
                    recognitionWarning = result.warning
                    hasRecognitionDraft = true
                }
            })
        } catch (_: Exception) {
            captureBusy = false
            photoState = "识别暂不可用，照片已保留，可对照照片手动填写"
        }
    }

    private func capture(fromAlbum: Bool): Unit {
        if (captureBusy || isBusy) { return }
        captureBusy = true
        recognitionConfirmed = false
        saveMessage = ""
        photoState = "请完成照片选择，随后在本机识别文字…"
        captureMedicineDirect(fromAlbum, { result =>
            captureBusy = false
            photoState = result.message
            if (result.status == "success") {
                // A new photo is a new draft. Never combine fields from different packages.
                itemName = result.name
                expiryDate = result.expiryDate
                productionDate = result.productionDate
                photoUri = result.imageUri
                photoReady = true
                recognitionText = result.rawText
                recognitionWarning = result.warning
                hasRecognitionDraft = true
                recognitionConfirmed = false
            } else if (result.status != "cancelled") {
                recognitionWarning = result.message
                // Preserve the complete previous draft on failure, including its image.
                // The failed image must never be shown beside a different medicine's fields.
            }
        })
    }
}
