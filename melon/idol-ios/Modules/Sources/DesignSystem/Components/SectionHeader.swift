import SwiftUI

/// Заголовок секции: «НОВИНКИ / 8 моделей зимней коллекции … ВСЕ →».
public struct SectionHeader: View {
    private let title: String
    private let subtitle: String?
    private let trailing: String?
    private let actionTitle: String?
    private let action: (() -> Void)?
    private let tint: Color

    public init(
        _ title: String,
        subtitle: String? = nil,
        trailing: String? = nil,
        actionTitle: String? = nil,
        tint: Color = .idolInk,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
        self.actionTitle = actionTitle
        self.tint = tint
        self.action = action
    }

    public var body: some View {
        HStack(alignment: subtitle == nil ? .center : .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .textRole(.section)
                    .foregroundStyle(tint)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .textRole(.caption)
                        .foregroundStyle(Color.idolMuted)
                }
            }
            Spacer(minLength: 0)
            if let trailing {
                Text(trailing)
                    .textRole(.caption)
                    .foregroundStyle(Color.idolMuted)
            }
            if let actionTitle, let action {
                Button(action: action) {
                    HStack(spacing: 6) {
                        Text(actionTitle).textRole(.button)
                        Image(systemName: "arrow.right").font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(tint)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Spacing.screen)
    }
}
