package ru.automatika.idol.feature.product

import kotlinx.coroutines.CoroutineScope
import ru.automatika.idol.arch.Reducer
import ru.automatika.idol.arch.Store
import ru.automatika.idol.feature.product.domain.CartAdding
import ru.automatika.idol.feature.product.domain.ProductLoading
import ru.automatika.idol.feature.product.domain.ProductRouting
import ru.automatika.idol.feature.product.presentation.ProductEffect
import ru.automatika.idol.feature.product.presentation.ProductEffectHandler
import ru.automatika.idol.feature.product.presentation.ProductEvent
import ru.automatika.idol.feature.product.presentation.ProductReducer
import ru.automatika.idol.feature.product.presentation.ProductState

typealias ProductStore = Store<ProductState, ProductEvent>

/** Точка сборки фичи: принимает порты, возвращает готовое хранилище экрана. */
object ProductModule {
    fun makeStore(
        productId: String,
        loader: ProductLoading,
        cart: CartAdding,
        router: ProductRouting,
        scope: CoroutineScope,
        decorate: (Reducer<ProductState, ProductEvent, ProductEffect>) -> Reducer<ProductState, ProductEvent, ProductEffect> = { it },
    ): ProductStore = Store(
        initial = ProductState(productId),
        reducer = decorate(ProductReducer),
        effectHandler = ProductEffectHandler(loader, cart, router),
        scope = scope,
    )
}
