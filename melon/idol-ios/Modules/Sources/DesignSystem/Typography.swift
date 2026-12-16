import CoreText
import SwiftUI

/// Montserrat — фирменный шрифт idol.ru (лицензия SIL OFL, файл рядом со шрифтами).
public enum IdolFonts {
    /// Регистрирует шрифты из ресурсов модуля. Вызывается один раз при запуске.
    @MainActor
    public static func register() {
        guard !isRegistered else { return }
        isRegistered = true
        let urls = Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: "Fonts") ?? []
        CTFontManagerRegisterFontURLs(urls as CFArray, .process, true, nil)
    }

    @MainActor private static var isRegistered = false
}

public enum IdolWeight: String, Sendable {
    case light = "Light"
    case regular = "Regular"
    case medium = "Medium"
    case semibold = "SemiBold"
    case bold = "Bold"
}

public extension Font {
    static func idol(_ weight: IdolWeight, _ size: CGFloat, relativeTo style: TextStyle = .body) -> Font {
        .custom("Montserrat-\(weight.rawValue)", size: size, relativeTo: style)
    }
}

/// Текстовые стили макета. Каждый стиль — шрифт, трекинг и регистр.
public enum TextRole: Sendable {
    case display        // заголовок баннера, 34 Light, прописные
    case title          // заголовок экрана товара
    case section        // «НОВИНКИ», «ДОСТАВКА»
    case overline       // надзаголовок, мелкие прописные с разрядкой
    case cardName       // название товара в карточке
    case price          // текущая цена
    case priceLarge     // цена на экране товара
    case oldPrice       // зачёркнутая цена
    case body
    case caption
    case button
    case tag
}

public extension View {
    func textRole(_ role: TextRole) -> some View {
        modifier(TextRoleModifier(role: role))
    }
}

private struct TextRoleModifier: ViewModifier {
    let role: TextRole

    func body(content: Content) -> some View {
        switch role {
        case .display:
            content.font(.idol(.light, 34, relativeTo: .largeTitle)).tracking(0.5).textCase(.uppercase)
        case .title:
            content.font(.idol(.medium, 17, relativeTo: .title3)).tracking(0.6).textCase(.uppercase)
        case .section:
            content.font(.idol(.medium, 17, relativeTo: .headline)).tracking(2.2).textCase(.uppercase)
        case .overline:
            content.font(.idol(.medium, 11, relativeTo: .caption)).tracking(2.4).textCase(.uppercase)
        case .cardName:
            content.font(.idol(.medium, 11, relativeTo: .footnote)).tracking(0.4).textCase(.uppercase)
        case .price:
            content.font(.idol(.semibold, 14, relativeTo: .subheadline))
        case .priceLarge:
            content.font(.idol(.semibold, 22, relativeTo: .title2))
        case .oldPrice:
            content.font(.idol(.regular, 11, relativeTo: .caption)).strikethrough().foregroundStyle(Color.idolMuted)
        case .body:
            content.font(.idol(.regular, 15, relativeTo: .body)).lineSpacing(5)
        case .caption:
            content.font(.idol(.regular, 12, relativeTo: .caption))
        case .button:
            content.font(.idol(.semibold, 12, relativeTo: .callout)).tracking(2).textCase(.uppercase)
        case .tag:
            content.font(.idol(.semibold, 10, relativeTo: .caption2)).tracking(0.8).textCase(.uppercase)
        }
    }
}
