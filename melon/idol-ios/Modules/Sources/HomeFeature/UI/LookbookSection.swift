import DesignSystem
import SwiftUI

/// Тёмный блок съёмки: заголовок, большое фото с отметкой товара и вещи из кадра.
struct LookbookSection: View {
    let lookbook: Lookbook
    let send: (HomeEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titles
            photo
            SectionHeader(lookbook.shootTitle, trailing: "\(lookbook.products.count) \(modelsWord)", tint: .idolPaper)
                .padding(.top, 28)
            ProductRail(
                lookbook.products.map { $0.cardModel(isFavorite: false) },
                cardWidth: 124,
                style: .dark,
                onTap: { send(.linkTapped(.product(id: $0))) }
            )
            .padding(.top, 20)
            .padding(.bottom, Spacing.section)
        }
        .background(Color.idolInk)
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lookbook.overline).textRole(.overline).foregroundStyle(Color.idolMuted)
            Text(lookbook.title).font(.idol(.light, 28)).textCase(.uppercase).tracking(0.5)
            Text(lookbook.subtitle).textRole(.body).opacity(0.75)
        }
        .foregroundStyle(Color.idolPaper)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.section)
        .padding(.bottom, 24)
    }

    private var photo: some View {
        RemoteImage(lookbook.imageURL, alignment: .top)
            .frame(height: 500)
            .overlay(alignment: .center) {
                Button { send(.linkTapped(.product(id: lookbook.featured.id))) } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lookbook.featured.name).textRole(.cardName)
                        Text(PriceFormat.rubles(lookbook.featured.price))
                            .textRole(.price)
                            .foregroundStyle(Color.idolSale)
                    }
                    .foregroundStyle(Color.idolInk)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color.idolPaper.opacity(0.94))
                }
                .buttonStyle(.plain)
                .offset(x: 70, y: -40)
            }
    }

    private var modelsWord: String {
        RussianPlural.models(lookbook.products.count)
    }
}

enum RussianPlural {
    /// «1 модель», «3 модели», «8 моделей».
    static func models(_ count: Int) -> String {
        let mod100 = count % 100
        let mod10 = count % 10
        if (11...14).contains(mod100) { return "моделей" }
        switch mod10 {
        case 1: return "модель"
        case 2...4: return "модели"
        default: return "моделей"
        }
    }
}
