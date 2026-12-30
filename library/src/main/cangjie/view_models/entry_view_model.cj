package ohos_app_cangjie_common_library.view_models

import std.collection.ArrayList
import std.time.DateTime
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.repositories.*
import ohos_app_cangjie_common_library.services.*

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
public class EntryViewModel {
    private var repository: IItemRepository
    private var expiration: IExpirationService
    private var validationService: IItemValidationService
    private var categoryService: ICategoryService
    private var captureService: IMedicineCaptureService
    private var menuNavigation: IMenuNavigationService
    private var contentNavigation: IContentNavigationService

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
    @Publish public var editingId: Int64 = -1
    @Publish public var isBusy: Bool = false
    @Publish public var captureBusy: Bool = false
    @Publish public var photoState: String = "选择药品照片辅助填写，也可以直接手动录入"
    @Publish public var photoReady: Bool = false
    @Publish public var photoUri: String = ""
    @Publish public var recognitionPhotoUris: Array<String> = []
    @Publish public var recognitionText: String = ""
    @Publish public var recognitionWarning: String = ""
    @Publish public var recognitionConfirmed: Bool = false
    @Publish public var hasRecognitionDraft: Bool = false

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

    private func resetRecognition(): Unit {
        captureService.releasePreview()
        photoState = "选择药品照片辅助填写，也可以直接手动录入"
        photoReady = false
        photoUri = ""
        recognitionPhotoUris = []
        recognitionText = ""
        recognitionWarning = ""
        hasRecognitionDraft = false
        recognitionConfirmed = false
    }

    public func startNewItem(): Unit {
        if (captureBusy || isBusy) { return }
        editingId = -1
        itemName = ""
        category = categoryService.defaultCategory()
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

    public func beginEdit(itemId: Int64): Unit {
        if (captureBusy || isBusy) { return }
        let all = if (repository.isAvailable()) { repository.listAll() } else { ArrayList<HouseholdItem>() }
        if (repository.lastError() != "") {
            saveMessage = repository.lastError()
            return
        }
        var found: ?HouseholdItem = None
        for (item in all) {
            if (item.id == itemId) { found = item; break }
        }
        if (let Some(item) <- found) {
            editingId = item.id
            itemName = item.name
            category = item.category
            configureQuantity(item.quantity)
            expiryDate = item.expiryDate
            productionDate = item.productionDate
            saveMessage = ""
            resetRecognition()
        } else {
            editingId = -1
            saveMessage = "药品记录已不存在，请刷新清单后重新选择"
        }
    }

    private func nextItemId(): Int64 {
        var maxId: Int64 = 0
        if (repository.isAvailable()) {
            let all = repository.listAll()
            for (item in all) {
                if (item.id > maxId) { maxId = item.id }
            }
        }
        maxId + 1
    }

    public func saveItem(): Unit {
        if (isBusy || captureBusy) { return }
        if (!repository.isAvailable()) {
            saveMessage = "本机存储暂不可用，请刷新或重启应用后再保存"
            return
        }
        let error = validationService.validateItem(itemName, category, quantity, expiryDate, productionDate)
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
        } else {
            saveMessage = if (repository.lastError() != "") {
                repository.lastError()
            } else {
                "保存失败，填写内容已保留，请刷新后重试"
            }
            isBusy = false
        }
    }

    public func confirmRecognition(value: Bool): Unit { recognitionConfirmed = value }
    public func recognizeMedicinePhoto(): Unit { openPhotoPicker() }
    public func chooseMedicinePhoto(): Unit { openPhotoPicker() }

    public func openPhotoPicker(): Unit {
        if (captureBusy || isBusy) { return }
        contentNavigation.push(ContentRoutes.photoPicker,
            PhotoPickerParameter(onSelected: { selected: Array<String> => this.beginBatchRecognition(selected) }))
    }

    private func beginBatchRecognition(selected: Array<String>): Unit {
        if (captureBusy || isBusy || selected.size == 0) { return }
        captureBusy = true
        recognitionPhotoUris = selected
        photoUri = selected[0]
        photoReady = true
        itemName = ""
        productionDate = ""
        expiryDate = ""
        recognitionText = ""
        recognitionWarning = ""
        recognitionConfirmed = false
        hasRecognitionDraft = false
        photoState = "正在通过电脑服务依次识别 ${selected.size} 张照片…"
        try {
            captureService.recognizePhotos(selected, { result: MedicineCaptureResult =>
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
}

extend EntryViewModel <: ViewModelBase {
    public func setParameter(parameter: ViewModelParameter): Unit {
        match (parameter) {
            case request: EntryParameter =>
                if (request.itemId < 0) { startNewItem() } else { beginEdit(request.itemId) }
            case _ => ()
        }
    }
}
