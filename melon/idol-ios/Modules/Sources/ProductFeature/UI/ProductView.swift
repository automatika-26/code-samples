import DesignSystem
import SwiftUI

/// Экран товара: галерея, выбор размера, описание, весь образ и рекомендации.
public struct ProductView: View {
    private let store: ProductStore

    public init(store: ProductStore) {
        self.store = store
    }

    public var body: some View {
        content
            .task { store.send(.onAppear) }
            .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private var content: some View {
        switch store.state.phase {
        case .loading:
            LoadingStateView()
                .overlay(alignment: .topLeading) { backButton }
        case .failed(let message):
            ErrorStateView(title: "Товар недоступен", message: message) {
                store.send(.retryTapped)
            }
            .overlay(alignment: .topLeading) { backButton }
        case .loaded(let product):
            ProductContentView(product: product, state: store.state, send: { store.send($0) })
        }
    }

    private var backButton: some View {
        GlassIconButton("chevron.left", label: "Назад") { store.send(.closeTapped) }
            .padding(.horizontal, 16)
    }
}

struct ProductContentView: View {
    let product: ProductDetails
    let state: ProductState
    let send: (ProductEvent) -> Void

    @State private var isHeaderCompact = false

    private static let galleryHeight: CGFloat = 520
    private static let lookAnchor = "whole-look"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    ProductGallery(
                        product: product,
                        index: Binding(get: { state.galleryIndex }, set: { send(.galleryPageChanged($0)) }),
                        height: Self.galleryHeight,
                        onWholeLook: product.wholeLook == nil ? nil : {
                            withAnimation(.smooth) { proxy.scrollTo(Self.lookAnchor, anchor: .top) }
                        }
                    )
                    ProductThumbnails(gallery: product.gallery, selected: state.galleryIndex) {
                        send(.galleryPageChanged($0))
                    }
                    ProductInfoSection(product: product)
                    SizeSelectorSection(product: product, selectedSize: state.selectedSize, send: send)
                    DeliverySection(delivery: product.delivery)
                    AboutSection(product: product)
                    MeasurementsSection(measurements: product.measurements)
                    CareSection(composition: product.composition, care: product.care)
                    InfoAccordions(sections: product.infoSections, expanded: state.expandedSections) {
                        send(.sectionToggled(id: $0))
                    }
                    if let look = product.wholeLook {
                        WholeLookSection(look: look, currentID: product.id) { send(.addLookToCartTapped) }
                            .id(Self.lookAnchor)
                    }
                    recommendations("Сочетается с", product.pairsWith)
                    recommendations("Похожие", product.similar)
                }
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > Self.galleryHeight - 140
            } action: { _, isCompact in
                withAnimation(.easeOut(duration: 0.2)) { isHeaderCompact = isCompact }
            }
        }
        .background(Color.idolPaper)
        .overlay(alignment: .top) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PurchaseBar(product: product, state: state, send: send)
        }
        .overlay(alignment: .bottom) { toast }
        .sheet(isPresented: Binding(get: { state.isSizeSheetPresented }, set: { if !$0 { send(.sizeSheetDismissed) } })) {
            SizeSheet(product: product, state: state, send: send)
        }
    }

    /// Над галереей — круглые кнопки; когда галерея уехала, появляется
    /// компактная тёмная шапка с названием: белый статус-бар остаётся читаемым.
    private var topBar: some View {
        HStack(spacing: 8) {
            GlassIconButton("chevron.left", label: "Назад") { send(.closeTapped) }
            Spacer()
            if isHeaderCompact {
                Text(product.name)
                    .textRole(.cardName)
                    .foregroundStyle(Color.idolPaper)
                    .lineLimit(1)
                    .transition(.opacity)
                Spacer()
            }
            if let url = product.shareURL {
                ShareLink(item: url) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.idolInk)
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial, in: Circle())
                        .background(Color.idolPaper.opacity(0.55), in: Circle())
                }
                .accessibilityLabel("Поделиться")
            }
            GlassIconButton(
                state.isFavorite ? "heart.fill" : "heart",
                label: state.isFavorite ? "Убрать из избранного" : "В избранное",
                tint: state.isFavorite ? .idolSale : .idolInk
            ) { send(.favoriteToggled) }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .background {
            if isHeaderCompact {
                Color.idolInk.ignoresSafeArea(edges: .top).transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private var toast: some View {
        switch state.cartStatus {
        case .added:
            ToastView("Добавлено в корзину")
                .padding(.bottom, 96)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .failed(let message):
            ToastView(message, systemImage: "exclamationmark.triangle")
                .padding(.bottom, 96)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .idle, .adding:
            EmptyView()
        }
    }

    private func recommendations(_ title: String, _ items: [ProductSummary]) -> some View {
        Group {
            if !items.isEmpty {
                VStack(alignment: .leading, spacing: 20) {
                    SectionHeader(title)
                    ProductRail(
                        items.map { $0.cardModel(isFavorite: state.favoriteRecommendations.contains($0.id)) },
                        onTap: { send(.recommendationTapped(id: $0)) },
                        onFavorite: { send(.recommendationFavoriteToggled(id: $0)) }
                    )
                }
                .padding(.vertical, 28)
            }
        }
    }
}

extension ProductSummary {
    func cardModel(isFavorite: Bool) -> ProductCardModel {
        ProductCardModel(
            id: id,
            imageURL: imageURL,
            name: name,
            price: price,
            oldPrice: oldPrice,
            discountPercent: discountPercent,
            tag: tag,
            isFavorite: isFavorite
        )
    }
}
