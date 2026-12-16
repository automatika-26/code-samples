import SwiftUI

/// Цена со старой ценой: «16 990 ₽  ~~25 990 ₽~~».
public struct PriceRow: View {
    private let current: Int
    private let old: Int?
    private let currentRole: TextRole
    private let tint: Color

    public init(current: Int, old: Int?, currentRole: TextRole = .price, tint: Color = .idolInk) {
        self.current = current
        self.old = old
        self.currentRole = currentRole
        self.tint = tint
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(PriceFormat.rubles(current))
                .textRole(currentRole)
                .foregroundStyle(old == nil ? tint : Color.idolSale)
            if let old {
                Text(PriceFormat.rubles(old))
                    .textRole(.oldPrice)
                    .accessibilityLabel("Старая цена \(PriceFormat.rubles(old))")
            }
        }
        .lineLimit(1)
        .fixedSize()
    }
}
