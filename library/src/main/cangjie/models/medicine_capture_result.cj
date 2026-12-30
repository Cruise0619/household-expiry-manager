package ohos_app_cangjie_common_library.models

public class MedicineCaptureResult {
    public var status: String = "failed"
    public var message: String = "识别失败，请重拍或手动填写"
    public var rawText: String = ""
    public var name: String = ""
    public var productionDate: String = ""
    public var expiryDate: String = ""
    public var imageUri: String = ""
    public var imagePath: String = ""
    public var warning: String = "识别可能有误，请逐项对照包装核对；规格不是库存数量。"
}
