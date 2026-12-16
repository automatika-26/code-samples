import DesignSystem
import SwiftUI

/// Переключатель «ЖЕНЩИНАМ / МУЖЧИНАМ / ПОДАРКИ» под баннером.
struct AudienceSwitch: View {
    let audiences: [Audience]
    let selectedID: String?
    let onSelect: (String) -> Void

    @Namespace private var underline

    var body: some View {
        HStack(spacing: 0) {
            ForEach(audiences) { audience in
                let isSelected = audience.id == selectedID
                Button { onSelect(audience.id) } label: {
                    Text(audience.title)
                        .textRole(.button)
                        .foregroundStyle(isSelected ? Color.idolInk : Color.idolMuted)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .overlay(alignment: .bottom) {
                            if isSelected {
                                Rectangle()
                                    .fill(Color.idolInk)
                                    .frame(height: 2)
                                    .matchedGeometryEffect(id: "underline", in: underline)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, Spacing.screen)
        .overlay(alignment: .bottom) { Hairline() }
        .animation(.snappy(duration: 0.25), value: selectedID)
    }
}
