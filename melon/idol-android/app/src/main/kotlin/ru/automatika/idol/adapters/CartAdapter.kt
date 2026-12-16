package ru.automatika.idol.adapters

import ru.automatika.idol.cart.CartLine
import ru.automatika.idol.cart.CartStoring
import ru.automatika.idol.feature.product.domain.CartAdding
import ru.automatika.idol.feature.product.domain.CartItem

/**
 * Адаптер: порт экрана товара [CartAdding] → модуль корзины [CartStoring].
 * Сообщает новое число вещей, чтобы обновить бейдж таб-бара.
 */
class CartAdapter(
    private val cart: CartStoring,
    private val onCountChange: (Int) -> Unit,
) : CartAdding {
    override suspend fun add(items: List<CartItem>) {
        val count = cart.add(items.map { CartLine(sku = it.productId, title = it.name, size = it.size, unitPrice = it.price) })
        onCountChange(count)
    }
}
