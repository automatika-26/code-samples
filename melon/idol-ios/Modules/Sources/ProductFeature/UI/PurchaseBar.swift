import DesignSystem
import SwiftUI

/// Закреплённая панель покупки: избранное и «ДОБАВИТЬ В КОРЗИНУ · цена».
struct PurchaseBar: View {
    let product: ProductDetails
    let state: ProductState
    let send: (ProductEvent) -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button { send(.favoriteToggled) } label: {
                Image(systemName: state.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 18))
                    .foregroundStyle(state.isFavorite ? Color.idolSale : Color.idolInk)
                    .frame(width: 52, height: 52)
                    .overlay { Rectangle().strokeBorder(Color.idolInk, lineWidth: 1) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(state.isFavorite ? "Убрать из избранного" : "В избранное")

            Button { send(.addToCartTapped) } label: {
                HStack {
                    Text("Добавить в корзину")
                    Spacer()
                    if state.cartStatus == .adding {
                        ProgressView().tint(.idolPaper)
                    } else {
                        Text(PriceFormat.rubles(product.price)).font(.idol(.semibold, 14)).tracking(0)
                    }
                }
            }
            .buttonStyle(IdolButtonStyle(.filled, height: 52, fullWidth: true))
            .disabled(state.cartStatus == .adding)
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(Color.idolPaper.shadow(.drop(color: .black.opacity(0.06), radius: 12, y: -4)))
    }
}
