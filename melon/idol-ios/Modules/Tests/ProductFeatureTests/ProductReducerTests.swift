import Foundation
import ProductFeature
import Testing

@Suite("ProductReducer")
struct ProductReducerTests {
    private let sut = ProductReducer()

    @Test
    func onAppear_loadsProductByID() {
        var state = ProductState(productID: "ID1")

        let effect = sut.reduce(&state, .onAppear)

        #expect(effect == .load(id: "ID1"))
    }

    @Test
    func sizeTapped_available_selectsSize() {
        var state = loadedState()

        _ = sut.reduce(&state, .sizeTapped("S"))

        #expect(state.selectedSize == "S")
    }

    @Test
    func sizeTapped_soldOut_isIgnored() {
        var state = loadedState(selectedSize: "S")

        _ = sut.reduce(&state, .sizeTapped("XS"))

        #expect(state.selectedSize == "S")
    }

    @Test
    func addToCart_withoutSize_opensSizeSheet() {
        var state = loadedState()

        let effect = sut.reduce(&state, .addToCartTapped)

        #expect(effect == nil)
        #expect(state.isSizeSheetPresented)
        #expect(state.pendingPurchase == .product)
    }

    @Test
    func addToCart_withSize_addsProduct() {
        var state = loadedState(selectedSize: "S")

        let effect = sut.reduce(&state, .addToCartTapped)

        #expect(effect == .addToCart([CartItem(productID: "ID1", name: "Платье", size: "S", price: 16990)]))
        #expect(state.cartStatus == .adding)
    }

    @Test
    func addToCart_whileAdding_isIgnored() {
        var state = loadedState(selectedSize: "S")
        _ = sut.reduce(&state, .addToCartTapped)

        let effect = sut.reduce(&state, .addToCartTapped)

        #expect(effect == nil)
    }

    @Test
    func sheetConfirm_afterLookPurchase_addsWholeLook() {
        var state = loadedState()
        _ = sut.reduce(&state, .addLookToCartTapped)
        _ = sut.reduce(&state, .sizeTapped("M"))

        let effect = sut.reduce(&state, .sheetConfirmTapped)

        #expect(effect == .addToCart([
            CartItem(productID: "ID1", name: "Платье", size: "M", price: 16990),
            CartItem(productID: "ID2", name: "Босоножки", size: nil, price: 12990),
        ]))
        #expect(state.isSizeSheetPresented == false)
        #expect(state.pendingPurchase == nil)
    }

    @Test
    func sheetConfirm_withoutSize_keepsSheetOpen() {
        var state = loadedState()
        _ = sut.reduce(&state, .addToCartTapped)

        let effect = sut.reduce(&state, .sheetConfirmTapped)

        #expect(effect == nil)
        #expect(state.isSizeSheetPresented)
    }

    @Test
    func addedToCart_showsToast_andSchedulesDismiss() {
        var state = loadedState(selectedSize: "S")
        _ = sut.reduce(&state, .addToCartTapped)

        let effect = sut.reduce(&state, .addedToCart)

        #expect(state.cartStatus == .added)
        #expect(effect == .dismissToastLater)
    }

    @Test
    func toastDismissed_resetsCartStatus() {
        var state = loadedState()
        state.cartStatus = .added

        _ = sut.reduce(&state, .toastDismissed)

        #expect(state.cartStatus == .idle)
    }

    @Test
    func galleryPageChanged_outOfRange_isIgnored() {
        var state = loadedState()

        _ = sut.reduce(&state, .galleryPageChanged(1))
        _ = sut.reduce(&state, .galleryPageChanged(99))

        #expect(state.galleryIndex == 1)
    }

    @Test
    func restockTapped_remembersSize() {
        var state = loadedState()

        _ = sut.reduce(&state, .restockTapped(size: "XS"))

        #expect(state.restockRequests == ["XS"])
    }

    @Test
    func recommendationTapped_opensProduct() {
        var state = loadedState()

        let effect = sut.reduce(&state, .recommendationTapped(id: "ID9"))

        #expect(effect == .openProduct(id: "ID9"))
    }

    private func loadedState(selectedSize: String? = nil) -> ProductState {
        ProductState(productID: "ID1", phase: .loaded(.stub()), selectedSize: selectedSize)
    }
}

@Suite("ProductDetails")
struct ProductDetailsTests {
    @Test
    func soldOutHint_listsSoldOutSizes() {
        #expect(ProductDetails.stub().soldOutHint == "XS и XL закончились — сообщим, когда появятся")
    }

    @Test
    func soldOutHint_allAvailable_isNil() {
        #expect(ProductDetails.stub(sizes: [.stub("S", available: true)]).soldOutHint == nil)
    }

    @Test
    func wholeLookTotal_sumsItems() {
        #expect(ProductDetails.stub().wholeLook?.total == 29980)
    }
}

extension SizeOption {
    static func stub(_ id: String, available: Bool) -> SizeOption {
        SizeOption(id: id, ru: "44", chest: 88, waist: 69, hips: 96, isAvailable: available)
    }
}

extension ProductDetails {
    static func stub(sizes: [SizeOption] = [
        .stub("XS", available: false), .stub("S", available: true), .stub("M", available: true), .stub("XL", available: false),
    ]) -> ProductDetails {
        let dress = ProductSummary(id: "ID1", name: "Платье", imageURL: nil, price: 16990, oldPrice: nil, discountPercent: nil, tag: nil)
        let sandals = ProductSummary(id: "ID2", name: "Босоножки", imageURL: nil, price: 12990, oldPrice: nil, discountPercent: nil, tag: nil)
        return ProductDetails(
            id: "ID1", article: "ID1", name: "Платье", shareURL: nil, isNew: true,
            price: 16990, oldPrice: 25990, discountPercent: 35, bonusPoints: 850,
            gallery: [URL(string: "https://x.test/1.jpg")!, URL(string: "https://x.test/2.jpg")!],
            colorName: "Серебро", sizes: sizes, fitNote: "", storesCount: 9,
            delivery: Delivery(region: "Москва", options: []), description: "", features: [],
            measurements: Measurements(diagramURL: nil, sizeID: "S", modelHeight: 170, rows: []),
            composition: "", care: [], infoSections: [],
            wholeLook: WholeLook(photoURL: nil, items: [dress, sandals]),
            pairsWith: [], similar: []
        )
    }
}
