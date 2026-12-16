import SwiftUI

/// Данные карточки товара на языке дизайн-системы.
/// Фичи переводят в них свои доменные модели — дизайн-система о доменах не знает.
public struct ProductCardModel: Identifiable, Hashable, Sendable {
    public let id: String
    public let imageURL: URL?
    public let name: String
    public let price: Int
    public let oldPrice: Int?
    public let discountPercent: Int?
    public let tag: String?
    public let isFavorite: Bool

    public init(
        id: String,
        imageURL: URL?,
        name: String,
        price: Int,
        oldPrice: Int? = nil,
        discountPercent: Int? = nil,
        tag: String? = nil,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.imageURL = imageURL
        self.name = name
        self.price = price
        self.oldPrice = oldPrice
        self.discountPercent = discountPercent
        self.tag = tag
        self.isFavorite = isFavorite
    }
}

/// Карточка из каталога: фото на сером фоне, скидка, отметка, избранное,
/// название в две-три строки и цена, прижатая к низу — цены в ряду стоят на одной линии.
public struct ProductCard: View {
    public enum Style: Sendable {
        case light, dark
    }

    private let model: ProductCardModel
    private let width: CGFloat
    private let style: Style
    private let onTap: () -> Void
    private let onFavorite: (() -> Void)?

    public init(
        _ model: ProductCardModel,
        width: CGFloat = 164,
        style: Style = .light,
        onTap: @escaping () -> Void,
        onFavorite: (() -> Void)? = nil
    ) {
        self.model = model
        self.width = width
        self.style = style
        self.onTap = onTap
        self.onFavorite = onFavorite
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            photo
            Text(model.name)
                .textRole(.cardName)
                .foregroundStyle(textColor)
                .lineLimit(3)
                .lineSpacing(3)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
            Spacer(minLength: 12)
            PriceRow(current: model.price, old: model.oldPrice, tint: textColor)
        }
        .frame(width: width, alignment: .leading)
        .frame(maxHeight: .infinity, alignment: .top)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var textColor: Color { style == .dark ? .idolPaper : .idolInk }

    private var photo: some View {
        RemoteImage(model.imageURL, zoom: 1.16)
            .frame(width: width, height: width * 1.32)
            .overlay(alignment: .topLeading) { badges }
            .overlay(alignment: .topTrailing) { favoriteButton }
    }

    private var badges: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let discount = model.discountPercent {
                Text(PriceFormat.discount(discount)).textRole(.tag).foregroundStyle(Color.idolSale)
            }
            if let tag = model.tag {
                Text(tag).textRole(.tag).foregroundStyle(Color.idolInk)
            }
        }
        .padding(8)
    }

    @ViewBuilder
    private var favoriteButton: some View {
        if let onFavorite {
            Button(action: onFavorite) {
                Image(systemName: model.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 17))
                    .foregroundStyle(model.isFavorite ? Color.idolSale : Color.idolInk)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(model.isFavorite ? "Убрать из избранного" : "В избранное")
        }
    }
}

/// Горизонтальная лента карточек. Высота ряда — по самой высокой карточке.
public struct ProductRail: View {
    private let items: [ProductCardModel]
    private let cardWidth: CGFloat
    private let style: ProductCard.Style
    private let onTap: (ProductCardModel.ID) -> Void
    private let onFavorite: ((ProductCardModel.ID) -> Void)?

    public init(
        _ items: [ProductCardModel],
        cardWidth: CGFloat = 164,
        style: ProductCard.Style = .light,
        onTap: @escaping (ProductCardModel.ID) -> Void,
        onFavorite: ((ProductCardModel.ID) -> Void)? = nil
    ) {
        self.items = items
        self.cardWidth = cardWidth
        self.style = style
        self.onTap = onTap
        self.onFavorite = onFavorite
    }

    public var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Spacing.card) {
                ForEach(items) { item in
                    ProductCard(
                        item,
                        width: cardWidth,
                        style: style,
                        onTap: { onTap(item.id) },
                        onFavorite: onFavorite.map { callback in { callback(item.id) } }
                    )
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .scrollTargetLayout()
            .padding(.horizontal, Spacing.screen)
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
    }
}
