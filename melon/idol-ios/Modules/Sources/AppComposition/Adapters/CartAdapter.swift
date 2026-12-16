import Cart
import ProductFeature

/// Адаптер: порт экрана товара `CartAdding` → модуль корзины `CartStoring`.
/// Возвращает число вещей, чтобы декоратор обновил бейдж таб-бара.
struct CartAdapter: CartAdding {
    let cart: any CartStoring
    let onCountChange: @MainActor @Sendable (Int) -> Void

    func add(_ items: [CartItem]) async throws {
        let count = try await cart.add(items.map {
            CartLine(sku: $0.productID, title: $0.name, size: $0.size, unitPrice: $0.price)
        })
        await onCountChange(count)
    }
}
