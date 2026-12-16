package ru.automatika.idol.feature.product

import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.test.runTest
import ru.automatika.idol.feature.product.domain.CartItem
import ru.automatika.idol.feature.product.domain.ProductRouting
import ru.automatika.idol.feature.product.presentation.ProductEffect
import ru.automatika.idol.feature.product.presentation.ProductEffectHandler
import ru.automatika.idol.feature.product.presentation.ProductEvent
import java.io.IOException
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Duration.Companion.seconds

class ProductEffectHandlerTest {
    private val router = RouterSpy()
    private val item = CartItem("ID1", "Платье", "S", 16990)

    @Test
    fun load_success_emitsProductLoaded() = runTest {
        val sut = ProductEffectHandler(loader = { product() }, cart = {}, router = router)

        assertEquals(listOf<ProductEvent>(ProductEvent.ProductLoaded(product())), sut.handle(ProductEffect.Load("ID1")).toList())
    }

    @Test
    fun load_failure_emitsUserFacingMessage() = runTest {
        val sut = ProductEffectHandler(loader = { throw IOException() }, cart = {}, router = router)

        assertEquals(
            listOf<ProductEvent>(ProductEvent.ProductFailed(ProductEffectHandler.LOAD_ERROR)),
            sut.handle(ProductEffect.Load("ID1")).toList(),
        )
    }

    @Test
    fun addToCart_passesItemsToCart() = runTest {
        val added = mutableListOf<CartItem>()
        val sut = ProductEffectHandler(loader = { product() }, cart = { added += it }, router = router)

        val events = sut.handle(ProductEffect.AddToCart(listOf(item))).toList()

        assertEquals(listOf<ProductEvent>(ProductEvent.AddedToCart), events)
        assertEquals(listOf(item), added)
    }

    @Test
    fun addToCart_failure_emitsMessage() = runTest {
        val sut = ProductEffectHandler(loader = { product() }, cart = { throw IOException() }, router = router)

        assertEquals(
            listOf<ProductEvent>(ProductEvent.AddToCartFailed(ProductEffectHandler.CART_ERROR)),
            sut.handle(ProductEffect.AddToCart(listOf(item))).toList(),
        )
    }

    @Test
    fun dismissToastLater_waitsConfiguredDuration() = runTest {
        val sut = ProductEffectHandler(loader = { product() }, cart = {}, router = router, toastDuration = 2.seconds)

        val events = sut.handle(ProductEffect.DismissToastLater).toList()

        assertEquals(listOf<ProductEvent>(ProductEvent.ToastDismissed), events)
        assertEquals(2000, testScheduler.currentTime)
    }

    @Test
    fun closeAndOpenProduct_goThroughRouter() = runTest {
        val sut = ProductEffectHandler(loader = { product() }, cart = {}, router = router)

        sut.handle(ProductEffect.OpenProduct("ID2")).toList()
        sut.handle(ProductEffect.Close).toList()

        assertEquals(listOf("open ID2", "close"), router.calls)
    }

    private class RouterSpy : ProductRouting {
        val calls = mutableListOf<String>()

        override fun close() {
            calls += "close"
        }

        override fun openProduct(id: String) {
            calls += "open $id"
        }
    }
}
