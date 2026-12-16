import Foundation

/// Форматирует цену в рублях так, как на idol.ru: «16 990 ₽».
public enum PriceFormat {
    public static func rubles(_ amount: Int) -> String {
        formatter.string(from: amount as NSNumber).map { "\($0) ₽" } ?? "\(amount) ₽"
    }

    public static func discount(_ percent: Int) -> String {
        "−\(percent)%"
    }

    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "\u{00A0}"
        formatter.groupingSize = 3
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
