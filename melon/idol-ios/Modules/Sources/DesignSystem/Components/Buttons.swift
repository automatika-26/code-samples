import SwiftUI

/// Кнопки макета: прямоугольные, без скруглений, прописной текст с разрядкой.
public struct IdolButtonStyle: ButtonStyle {
    public enum Kind: Sendable {
        case filled      // чёрная, основное действие
        case inverted    // белая на тёмном фоне
        case outline     // контур на светлом фоне
        case outlineLight// контур на фото
    }

    private let kind: Kind
    private let height: CGFloat
    private let fullWidth: Bool

    public init(_ kind: Kind = .filled, height: CGFloat = 48, fullWidth: Bool = false) {
        self.kind = kind
        self.height = height
        self.fullWidth = fullWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
        StyledButton(configuration: configuration, kind: kind, height: height, fullWidth: fullWidth)
    }

    private struct StyledButton: View {
        let configuration: Configuration
        let kind: Kind
        let height: CGFloat
        let fullWidth: Bool
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .textRole(.button)
                .padding(.horizontal, 20)
                .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: height)
                .foregroundStyle(foreground)
                .background(background)
                .overlay { if hasBorder { Rectangle().strokeBorder(border, lineWidth: 1) } }
                .contentShape(Rectangle())
                .opacity(configuration.isPressed ? 0.75 : 1)
        }

        private var foreground: Color {
            guard isEnabled else { return .idolMuted }
            switch kind {
            case .filled, .outlineLight: return .idolPaper
            case .inverted, .outline: return .idolInk
            }
        }

        private var background: Color {
            switch kind {
            case .filled: isEnabled ? .idolInk : .idolMist
            case .inverted: .idolPaper
            case .outline, .outlineLight: .clear
            }
        }

        private var hasBorder: Bool { kind == .outline || kind == .outlineLight }
        private var border: Color { kind == .outlineLight ? .idolPaper : .idolInk }
    }
}

/// Круглая кнопка-иконка на стеклянной подложке — навигация поверх фото.
public struct GlassIconButton: View {
    private let systemImage: String
    private let label: String
    private let tint: Color
    private let action: () -> Void

    public init(_ systemImage: String, label: String, tint: Color = .idolInk, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.label = label
        self.tint = tint
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(.ultraThinMaterial, in: Circle())
                .background(Color.idolPaper.opacity(0.55), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
