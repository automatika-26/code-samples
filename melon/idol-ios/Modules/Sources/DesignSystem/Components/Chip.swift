import SwiftUI

/// Маленькая плашка-отметка: «НОВИНКА», «−35%».
public struct TagChip: View {
    public enum Kind: Sendable {
        case outline, sale
    }

    private let text: String
    private let kind: Kind

    public init(_ text: String, kind: Kind = .outline) {
        self.text = text
        self.kind = kind
    }

    public var body: some View {
        Text(text)
            .textRole(.tag)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .foregroundStyle(kind == .sale ? Color.idolPaper : Color.idolInk)
            .background(kind == .sale ? Color.idolSale : Color.clear)
            .overlay { if kind == .outline { Rectangle().strokeBorder(Color.idolInk, lineWidth: 1) } }
    }
}

/// Тонкий разделитель цвета `line`.
public struct Hairline: View {
    public init() {}

    public var body: some View {
        Rectangle().fill(Color.idolLine).frame(height: 1)
    }
}
