import SwiftUI

/// Цвета бренда IDOL, снятые с idol.ru и макета.
public extension Color {
    static let idolInk = Color(hex: 0x0A0A0A)
    static let idolPaper = Color.white
    static let idolMist = Color(hex: 0xF0F0F0)
    static let idolMuted = Color(hex: 0x8A8A8A)
    static let idolLine = Color(hex: 0xE4E4E4)
    static let idolSale = Color(hex: 0xC8102E)
    /// Фон фотостудии на главном баннере: фото продолжается в сплошную плашку.
    static let idolBand = Color(hex: 0xA50D25)

    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// Отступы сетки макета.
public enum Spacing {
    public static let screen: CGFloat = 20
    public static let section: CGFloat = 40
    public static let card: CGFloat = 12
}
