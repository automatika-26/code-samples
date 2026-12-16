public struct ProductState: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        case loading
        case loaded(ProductDetails)
        case failed(message: String)
    }

    /// Что положить в корзину после выбора размера в шторке.
    public enum Purchase: Equatable, Sendable {
        case product
        case wholeLook
    }

    public enum CartStatus: Equatable, Sendable {
        case idle
        case adding
        case added
        case failed(message: String)
    }

    public let productID: String
    public var phase: Phase
    public var galleryIndex: Int
    public var selectedSize: String?
    public var isSizeSheetPresented: Bool
    public var pendingPurchase: Purchase?
    public var cartStatus: CartStatus
    public var isFavorite: Bool
    public var favoriteRecommendations: Set<String>
    public var restockRequests: Set<String>
    public var expandedSections: Set<String>

    public init(
        productID: String,
        phase: Phase = .loading,
        galleryIndex: Int = 0,
        selectedSize: String? = nil,
        isSizeSheetPresented: Bool = false,
        pendingPurchase: Purchase? = nil,
        cartStatus: CartStatus = .idle,
        isFavorite: Bool = false,
        favoriteRecommendations: Set<String> = [],
        restockRequests: Set<String> = [],
        expandedSections: Set<String> = []
    ) {
        self.productID = productID
        self.phase = phase
        self.galleryIndex = galleryIndex
        self.selectedSize = selectedSize
        self.isSizeSheetPresented = isSizeSheetPresented
        self.pendingPurchase = pendingPurchase
        self.cartStatus = cartStatus
        self.isFavorite = isFavorite
        self.favoriteRecommendations = favoriteRecommendations
        self.restockRequests = restockRequests
        self.expandedSections = expandedSections
    }

    public var product: ProductDetails? {
        if case .loaded(let product) = phase { product } else { nil }
    }
}

public enum ProductEvent: Equatable, Sendable {
    case onAppear
    case retryTapped
    case productLoaded(ProductDetails)
    case productFailed(message: String)

    case galleryPageChanged(Int)
    case favoriteToggled
    case sizeTapped(String)
    case sizeGuideTapped
    case sizeSheetDismissed
    case restockTapped(size: String)
    case sectionToggled(id: String)

    case addToCartTapped
    case addLookToCartTapped
    case sheetConfirmTapped
    case addedToCart
    case addToCartFailed(message: String)
    case toastDismissed

    case recommendationTapped(id: String)
    case recommendationFavoriteToggled(id: String)
    case closeTapped
}

public enum ProductEffect: Equatable, Sendable {
    case load(id: String)
    case addToCart([CartItem])
    case dismissToastLater
    case close
    case openProduct(id: String)
}
