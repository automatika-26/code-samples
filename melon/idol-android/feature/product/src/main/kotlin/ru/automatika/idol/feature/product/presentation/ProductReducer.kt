package ru.automatika.idol.feature.product.presentation

import ru.automatika.idol.arch.Next
import ru.automatika.idol.arch.Reducer
import ru.automatika.idol.arch.next
import ru.automatika.idol.feature.product.domain.CartItem
import ru.automatika.idol.feature.product.presentation.ProductState.CartStatus
import ru.automatika.idol.feature.product.presentation.ProductState.Phase
import ru.automatika.idol.feature.product.presentation.ProductState.Purchase

object ProductReducer : Reducer<ProductState, ProductEvent, ProductEffect> {
    override fun reduce(state: ProductState, event: ProductEvent): Next<ProductState, ProductEffect> = when (event) {
        ProductEvent.OnAppear ->
            if (state.phase is Phase.Loading) state.next(ProductEffect.Load(state.productId)) else state.next()

        ProductEvent.RetryTapped ->
            state.copy(phase = Phase.Loading).next(ProductEffect.Load(state.productId))

        is ProductEvent.ProductLoaded -> state.copy(phase = Phase.Loaded(event.product), galleryIndex = 0).next()

        is ProductEvent.ProductFailed -> state.copy(phase = Phase.Failed(event.message)).next()

        is ProductEvent.GalleryPageChanged -> {
            val gallery = state.product?.gallery.orEmpty()
            if (event.index in gallery.indices) state.copy(galleryIndex = event.index).next() else state.next()
        }

        ProductEvent.FavoriteToggled -> state.copy(isFavorite = !state.isFavorite).next()

        is ProductEvent.SizeTapped ->
            if (state.product?.size(event.id)?.isAvailable == true) state.copy(selectedSize = event.id).next() else state.next()

        ProductEvent.SizeGuideTapped -> state.copy(pendingPurchase = null, isSizeSheetPresented = true).next()

        ProductEvent.SizeSheetDismissed -> state.copy(isSizeSheetPresented = false, pendingPurchase = null).next()

        is ProductEvent.RestockTapped -> state.copy(restockRequests = state.restockRequests + event.size).next()

        is ProductEvent.SectionToggled -> state.copy(expandedSections = state.expandedSections.toggled(event.id)).next()

        ProductEvent.AddToCartTapped -> purchase(Purchase.Product, state)

        ProductEvent.AddLookToCartTapped -> purchase(Purchase.WholeLook, state)

        ProductEvent.SheetConfirmTapped ->
            if (state.selectedSize == null) {
                state.next()
            } else {
                purchase(
                    state.pendingPurchase ?: Purchase.Product,
                    state.copy(isSizeSheetPresented = false, pendingPurchase = null),
                )
            }

        ProductEvent.AddedToCart -> state.copy(cartStatus = CartStatus.Added).next(ProductEffect.DismissToastLater)

        is ProductEvent.AddToCartFailed ->
            state.copy(cartStatus = CartStatus.Failed(event.message)).next(ProductEffect.DismissToastLater)

        ProductEvent.ToastDismissed ->
            if (state.cartStatus == CartStatus.Adding) state.next() else state.copy(cartStatus = CartStatus.Idle).next()

        is ProductEvent.RecommendationTapped -> state.next(ProductEffect.OpenProduct(event.id))

        is ProductEvent.RecommendationFavoriteToggled ->
            state.copy(favoriteRecommendations = state.favoriteRecommendations.toggled(event.id)).next()

        ProductEvent.CloseTapped -> state.next(ProductEffect.Close)
    }

    /** Без размера покупку не оформить: сначала открываем шторку выбора. */
    private fun purchase(purchase: Purchase, state: ProductState): Next<ProductState, ProductEffect> {
        val product = state.product
        if (product == null || state.cartStatus == CartStatus.Adding) return state.next()
        val size = state.selectedSize
            ?: return state.copy(pendingPurchase = purchase, isSizeSheetPresented = true).next()

        val main = CartItem(productId = product.id, name = product.name, size = size, price = product.price)
        val items = when (purchase) {
            Purchase.Product -> listOf(main)
            Purchase.WholeLook -> listOf(main) + product.wholeLook?.items.orEmpty()
                .filter { it.id != product.id }
                .map { CartItem(productId = it.id, name = it.name, size = null, price = it.price) }
        }
        return state.copy(cartStatus = CartStatus.Adding).next(ProductEffect.AddToCart(items))
    }
}

internal fun <T> Set<T>.toggled(element: T): Set<T> = if (element in this) this - element else this + element
