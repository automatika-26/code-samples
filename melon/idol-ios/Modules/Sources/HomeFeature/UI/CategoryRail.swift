import DesignSystem
import SwiftUI

/// Категории: пэкшоты в рамке и подпись, распродажа — красным.
struct CategoryRail: View {
    let categories: [HomeCategory]
    let onTap: (HomeCategory) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(categories) { category in
                    Button { onTap(category) } label: {
                        VStack(spacing: 8) {
                            RemoteImage(category.imageURL, zoom: 1.2)
                                .frame(width: 76, height: 92)
                            Text(category.title)
                                .font(.idol(.semibold, 9.5))
                                .tracking(0.2)
                                .textCase(.uppercase)
                                .foregroundStyle(category.isSale ? Color.idolSale : Color.idolInk)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(width: 76)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.screen)
        }
        .scrollIndicators(.hidden)
        .padding(.top, 20)
    }
}
