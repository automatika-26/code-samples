/// Корзина. Модуль ничего не знает об экранах: у него свои типы,
/// а экран товара подключается через адаптер в composition root.
public struct CartLine: Equatable, Sendable {
    public let sku: String
    public let title: String
    public let size: String?
    public let unitPrice: Int
    public var quantity: Int

    public init(sku: String, title: String, size: String?, unitPrice: Int, quantity: Int = 1) {
        self.sku = sku
        self.title = title
        self.size = size
        self.unitPrice = unitPrice
        self.quantity = quantity
    }
}

public protocol CartStoring: Sendable {
    /// Добавляет позиции и возвращает общее число вещей в корзине.
    @discardableResult
    func add(_ lines: [CartLine]) async throws -> Int
    func lines() async -> [CartLine]
}

/// Корзина в памяти: одинаковые товар и размер складываются в одну строку.
public actor InMemoryCart: CartStoring {
    private var storage: [CartLine] = []

    public init() {}

    @discardableResult
    public func add(_ lines: [CartLine]) -> Int {
        for line in lines {
            if let index = storage.firstIndex(where: { $0.sku == line.sku && $0.size == line.size }) {
                storage[index].quantity += line.quantity
            } else {
                storage.append(line)
            }
        }
        return itemCount
    }

    public func lines() -> [CartLine] {
        storage
    }

    private var itemCount: Int {
        storage.reduce(0) { $0 + $1.quantity }
    }
}
