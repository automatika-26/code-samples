package ru.automatika.idol.feature.product.domain

import androidx.annotation.MainThread

/* Порты экрана товара. Реализации подключает composition root. */

fun interface ProductLoading {
    suspend fun loadProduct(id: String): ProductDetails
}

/** Позиция, которую экран просит положить в корзину. */
data class CartItem(
    val productId: String,
    val name: String,
    val size: String?,
    val price: Int,
)

fun interface CartAdding {
    suspend fun add(items: List<CartItem>)
}

interface ProductRouting {
    @MainThread
    fun close()

    @MainThread
    fun openProduct(id: String)
}
