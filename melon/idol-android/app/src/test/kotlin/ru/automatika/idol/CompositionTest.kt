package ru.automatika.idol

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.async
import kotlinx.coroutines.test.runTest
import ru.automatika.idol.adapters.CartAdapter
import ru.automatika.idol.cart.InMemoryCart
import ru.automatika.idol.decorators.InFlightCache
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.product.domain.CartItem
import ru.automatika.idol.navigation.AppRoute
import ru.automatika.idol.navigation.AppRouter
import ru.automatika.idol.navigation.AppTab
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class CompositionTest {
    @Test
    fun cache_repeatedRequest_hitsDecorateeOnce() = runTest {
        var loads = 0
        val sut = InFlightCache<String, String>(backgroundScope)

        sut.get("a") { loads++; "A" }
        val second = sut.get("a") { loads++; "A2" }

        assertEquals("A", second)
        assertEquals(1, loads)
    }

    @Test
    fun cache_concurrentRequests_shareOneLoad() = runTest {
        var loads = 0
        val gate = CompletableDeferred<Unit>()
        val sut = InFlightCache<String, String>(backgroundScope)
        val load: suspend () -> String = { loads++; gate.await(); "A" }

        val first = async { sut.get("a", load) }
        val second = async { sut.get("a", load) }
        testScheduler.runCurrent()
        gate.complete(Unit)

        assertEquals(listOf("A", "A"), listOf(first.await(), second.await()))
        assertEquals(1, loads)
    }

    @Test
    fun cartAdapter_mapsItems_andReportsCount() = runTest {
        val cart = InMemoryCart()
        var count = 0
        val sut = CartAdapter(cart, onCountChange = { count = it })

        sut.add(listOf(CartItem("ID1", "Платье", "S", 16990), CartItem("ID2", "Босоножки", null, 12990)))

        assertEquals(2, count)
        assertEquals(listOf("ID1", "ID2"), cart.lines().map { it.sku })
    }

    @Test
    fun router_openProduct_pushesProduct_andCloseGoesBack() {
        val sut = AppRouter()

        sut.open(HomeLink.Product("ID1"))
        sut.close()
        sut.close()

        assertEquals(listOf<AppRoute>(AppRoute.Home), sut.backStack.toList())
    }

    @Test
    fun router_handleDeepLink_resetsStackOnHomeTab() {
        val sut = AppRouter()
        sut.selectedTab = AppTab.Cart
        sut.open(HomeLink.Search)

        val handled = sut.handle("idol://product/ID6421148703")

        assertTrue(handled)
        assertEquals(AppTab.Home, sut.selectedTab)
        assertEquals(listOf(AppRoute.Home, AppRoute.Product("ID6421148703")), sut.backStack.toList())
    }

    @Test
    fun router_unknownLink_isIgnored() {
        val sut = AppRouter()

        assertFalse(sut.handle("https://idol.ru"))
        assertEquals(listOf<AppRoute>(AppRoute.Home), sut.backStack.toList())
    }
}
