/// Порты экрана товара. Реализации подключает composition root.
public protocol ProductLoading: Sendable {
    func loadProduct(id: String) async throws -> ProductDetails
}

/// Позиция, которую экран просит положить в корзину.
public struct CartItem: Equatable, Sendable {
    public let productID: String
    public let name: String
    public let size: String?
    public let price: Int

    public init(productID: String, name: String, size: String?, price: Int) {
        self.productID = productID
        self.name = name
        self.size = size
        self.price = price
    }
}

public protocol CartAdding: Sendable {
    func add(_ items: [CartItem]) async throws
}

@MainActor
public protocol ProductRouting: AnyObject, Sendable {
    func close()
    func openProduct(id: String)
}
