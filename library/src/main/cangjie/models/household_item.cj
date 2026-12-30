package ohos_app_cangjie_common_library.models

public class HouseholdItem {
    public let id: Int64
    public let name: String
    public let category: String
    public let quantity: String
    public let productionDate: String
    public let expiryDate: String
    public let status: String

    public init(id: Int64, name: String, category: String, quantity: String,
        expiryDate: String, status: String, productionDate!: String = "") {
        this.productionDate = productionDate
        this.id = id
        this.name = name
        this.category = category
        this.quantity = quantity
        this.expiryDate = expiryDate
        this.status = status
    }
}
