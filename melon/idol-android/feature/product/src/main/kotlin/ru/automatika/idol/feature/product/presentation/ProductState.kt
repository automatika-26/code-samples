package ru.automatika.idol.feature.product.presentation

import ru.automatika.idol.feature.product.domain.CartItem
import ru.automatika.idol.feature.product.domain.ProductDetails

data class ProductState(
    val productId: String,
    val phase: Phase = Phase.Loading,
    val galleryIndex: Int = 0,
    val selectedSize: String? = null,
    val isSizeSheetPresented: Boolean = false,
    val pendingPurchase: Purchase? = null,
    val cartStatus: CartStatus = CartStatus.Idle,
    val isFavorite: Boolean = false,
    val favoriteRecommendations: Set<String> = emptySet(),
    val restockRequests: Set<String> = emptySet(),
    val expandedSections: Set<String> = emptySet(),
) {
    sealed interface Phase {
        data object Loading : Phase
        data class Loaded(val product: ProductDetails) : Phase
        data class Failed(val message: String) : Phase
    }

    /** Что положить в корзину после выбора размера в шторке. */
    enum class Purchase { Product, WholeLook }

    sealed interface CartStatus {
        data object Idle : CartStatus
        data object Adding : CartStatus
        data object Added : CartStatus
        data class Failed(val message: String) : CartStatus
    }

    val product: ProductDetails?
        get() = (phase as? Phase.Loaded)?.product
}

sealed interface ProductEvent {
    data object OnAppear : ProductEvent
    data object RetryTapped : ProductEvent
    data class ProductLoaded(val product: ProductDetails) : ProductEvent
    data class ProductFailed(val message: String) : ProductEvent

    data class GalleryPageChanged(val index: Int) : ProductEvent
    data object FavoriteToggled : ProductEvent
    data class SizeTapped(val id: String) : ProductEvent
    data object SizeGuideTapped : ProductEvent
    data object SizeSheetDismissed : ProductEvent
    data class RestockTapped(val size: String) : ProductEvent
    data class SectionToggled(val id: String) : ProductEvent

    data object AddToCartTapped : ProductEvent
    data object AddLookToCartTapped : ProductEvent
    data object SheetConfirmTapped : ProductEvent
    data object AddedToCart : ProductEvent
    data class AddToCartFailed(val message: String) : ProductEvent
    data object ToastDismissed : ProductEvent

    data class RecommendationTapped(val id: String) : ProductEvent
    data class RecommendationFavoriteToggled(val id: String) : ProductEvent
    data object CloseTapped : ProductEvent
}

sealed interface ProductEffect {
    data class Load(val id: String) : ProductEffect
    data class AddToCart(val items: List<CartItem>) : ProductEffect
    data object DismissToastLater : ProductEffect
    data object Close : ProductEffect
    data class OpenProduct(val id: String) : ProductEffect
}
