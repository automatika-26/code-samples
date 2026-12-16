import DesignSystem
import SwiftUI

/// Плавающая стеклянная капсула вкладок из макета.
struct FloatingTabBar: View {
    @Binding var selected: AppTab
    let cartCount: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button { selected = tab } label: { item(tab) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab.title)
                    .accessibilityValue(tab == .cart && cartCount > 0 ? "\(cartCount) в корзине" : "")
                    .accessibilityAddTraits(tab == selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 64)
        .modifier(GlassCapsule())
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }

    private func item(_ tab: AppTab) -> some View {
        let isSelected = tab == selected
        return VStack(spacing: 4) {
            Image(systemName: isSelected ? "\(tab.icon).fill" : tab.icon)
                .font(.system(size: 19))
                .overlay(alignment: .topTrailing) {
                    if tab == .cart && cartCount > 0 {
                        Text("\(cartCount)")
                            .font(.idol(.semibold, 9))
                            .foregroundStyle(Color.idolPaper)
                            .frame(minWidth: 16, minHeight: 16)
                            .background(Color.idolInk, in: Circle())
                            .offset(x: 9, y: -6)
                            .transition(.scale)
                    }
                }
            Text(tab.title).font(.idol(isSelected ? .semibold : .regular, 10))
        }
        .foregroundStyle(isSelected ? Color.idolInk : Color.idolMuted)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .animation(.spring(duration: 0.3), value: cartCount)
    }
}

private struct GlassCapsule: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content
                .background(.regularMaterial, in: Capsule())
                .shadow(color: .black.opacity(0.08), radius: 16, y: 6)
        }
    }
}
