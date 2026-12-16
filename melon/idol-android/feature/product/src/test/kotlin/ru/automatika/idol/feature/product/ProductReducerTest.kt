package ru.automatika.idol.feature.product

import ru.automatika.idol.feature.product.domain.CartItem
import ru.automatika.idol.feature.product.domain.SizeOption
import ru.automatika.idol.feature.product.presentation.ProductEffect
import ru.automatika.idol.feature.product.presentation.ProductEvent
import ru.automatika.idol.feature.product.presentation.ProductReducer
import ru.automatika.idol.feature.product.presentation.ProductState
import ru.automatika.idol.feature.product.presentation.ProductState.CartStatus
import ru.automatika.idol.feature.product.presentation.ProductState.Purchase
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ProductReducerTest {
    private val sut = ProductReducer

    private fun loaded(selectedSize: String? = null) =
        ProductState(productId = "ID1", phase = ProductState.Phase.Loaded(product()), selectedSize = selectedSize)

    @Test
    fun onAppear_loadsProductById() {
        assertEquals(ProductEffect.Load("ID1"), sut.reduce(ProductState("ID1"), ProductEvent.OnAppear).effect)
    }

    @Test
    fun sizeTapped_available_selectsSize() {
        assertEquals("S", sut.reduce(loaded(), ProductEvent.SizeTapped("S")).state.selectedSize)
    }

    @Test
    fun sizeTapped_soldOut_isIgnored() {
        assertEquals("S", sut.reduce(loaded("S"), ProductEvent.SizeTapped("XS")).state.selectedSize)
    }

    @Test
    fun addToCart_withoutSize_opensSizeSheet() {
        val next = sut.reduce(loaded(), ProductEvent.AddToCartTapped)

        assertNull(next.effect)
        assertTrue(next.state.isSizeSheetPresented)
        assertEquals(Purchase.Product, next.state.pendingPurchase)
    }

    @Test
    fun addToCart_withSize_addsProduct() {
        val next = sut.reduce(loaded("S"), ProductEvent.AddToCartTapped)

        assertEquals(ProductEffect.AddToCart(listOf(CartItem("ID1", "Платье", "S", 16990))), next.effect)
        assertEquals(CartStatus.Adding, next.state.cartStatus)
    }

    @Test
    fun addToCart_whileAdding_isIgnored() {
        val adding = sut.reduce(loaded("S"), ProductEvent.AddToCartTapped).state

        assertNull(sut.reduce(adding, ProductEvent.AddToCartTapped).effect)
    }

    @Test
    fun sheetConfirm_afterLookPurchase_addsWholeLook() {
        val withSheet = sut.reduce(loaded(), ProductEvent.AddLookToCartTapped).state
        val withSize = sut.reduce(withSheet, ProductEvent.SizeTapped("M")).state

        val next = sut.reduce(withSize, ProductEvent.SheetConfirmTapped)

        assertEquals(
            ProductEffect.AddToCart(listOf(CartItem("ID1", "Платье", "M", 16990), CartItem("ID2", "Вещь ID2", null, 12990))),
            next.effect,
        )
        assertFalse(next.state.isSizeSheetPresented)
        assertNull(next.state.pendingPurchase)
    }

    @Test
    fun sheetConfirm_withoutSize_keepsSheetOpen() {
        val withSheet = sut.reduce(loaded(), ProductEvent.AddToCartTapped).state

        val next = sut.reduce(withSheet, ProductEvent.SheetConfirmTapped)

        assertNull(next.effect)
        assertTrue(next.state.isSizeSheetPresented)
    }

    @Test
    fun addedToCart_showsToast_andSchedulesDismiss() {
        val next = sut.reduce(loaded("S"), ProductEvent.AddedToCart)

        assertEquals(CartStatus.Added, next.state.cartStatus)
        assertEquals(ProductEffect.DismissToastLater, next.effect)
    }

    @Test
    fun toastDismissed_resetsCartStatus() {
        val state = loaded().copy(cartStatus = CartStatus.Added)

        assertEquals(CartStatus.Idle, sut.reduce(state, ProductEvent.ToastDismissed).state.cartStatus)
    }

    @Test
    fun galleryPageChanged_outOfRange_isIgnored() {
        assertEquals(0, sut.reduce(loaded(), ProductEvent.GalleryPageChanged(7)).state.galleryIndex)
    }

    @Test
    fun restockTapped_remembersSize() {
        assertEquals(setOf("XS"), sut.reduce(loaded(), ProductEvent.RestockTapped("XS")).state.restockRequests)
    }

    @Test
    fun recommendationTapped_opensProduct() {
        assertEquals(ProductEffect.OpenProduct("ID9"), sut.reduce(loaded(), ProductEvent.RecommendationTapped("ID9")).effect)
    }

    @Test
    fun soldOutHint_listsSoldOutSizes() {
        val sizes = listOf(
            SizeOption("XS", "42", 0, 0, 0, isAvailable = false),
            SizeOption("S", "44", 0, 0, 0, isAvailable = true),
            SizeOption("XL", "50", 0, 0, 0, isAvailable = false),
        )

        assertEquals("XS и XL закончились — сообщим, когда появятся", product(sizes).soldOutHint)
    }

    @Test
    fun soldOutHint_allAvailable_isNull() {
        assertNull(product(listOf(SizeOption("S", "44", 0, 0, 0, isAvailable = true))).soldOutHint)
    }

    @Test
    fun wholeLookTotal_sumsItems() {
        assertEquals(29980, product().wholeLook?.total)
    }
}
