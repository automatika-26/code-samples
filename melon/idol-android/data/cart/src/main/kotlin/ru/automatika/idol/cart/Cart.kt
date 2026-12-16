package ru.automatika.idol.cart

import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/**
 * Строка корзины. Модуль ничего не знает об экранах: у него свои типы,
 * а экран товара подключается через адаптер в composition root.
 */
data class CartLine(
    val sku: String,
    val title: String,
    val size: String?,
    val unitPrice: Int,
    val quantity: Int = 1,
)

interface CartStoring {
    /** Добавляет позиции и возвращает общее число вещей в корзине. */
    suspend fun add(lines: List<CartLine>): Int

    suspend fun lines(): List<CartLine>
}

/** Корзина в памяти: одинаковые товар и размер складываются в одну строку. */
class InMemoryCart : CartStoring {
    private val mutex = Mutex()
    private val storage = mutableListOf<CartLine>()

    override suspend fun add(lines: List<CartLine>): Int = mutex.withLock {
        for (line in lines) {
            val index = storage.indexOfFirst { it.sku == line.sku && it.size == line.size }
            if (index >= 0) {
                storage[index] = storage[index].copy(quantity = storage[index].quantity + line.quantity)
            } else {
                storage += line
            }
        }
        storage.sumOf { it.quantity }
    }

    override suspend fun lines(): List<CartLine> = mutex.withLock { storage.toList() }
}
