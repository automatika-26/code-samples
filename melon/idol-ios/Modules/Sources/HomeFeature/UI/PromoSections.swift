import DesignSystem
import SwiftUI

/// Две плитки «ПОДАРКИ / АКСЕССУАРЫ».
struct PromoTilesSection: View {
    let tiles: [PromoTile]
    let onTap: (PromoTile) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(tiles) { tile in
                Button { onTap(tile) } label: {
                    RemoteImage(tile.imageURL, alignment: .top)
                        .frame(height: 190)
                        .overlay { BottomShade(strength: 0.6) }
                        .overlay(alignment: .bottomLeading) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(tile.title).textRole(.button)
                                    Spacer()
                                    Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .medium))
                                }
                                Text(tile.subtitle).font(.idol(.regular, 12)).opacity(0.85)
                            }
                            .foregroundStyle(Color.idolPaper)
                            .padding(14)
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.vertical, Spacing.section)
    }
}

/// Большой баннер с заголовком и кнопкой-контуром: «МУЖЧИНАМ».
struct PromoBannerSection: View {
    let banner: PromoBanner
    let onTap: () -> Void

    var body: some View {
        RemoteImage(banner.imageURL, alignment: .top)
            .frame(height: 440)
            .overlay { BottomShade(strength: 0.75) }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(banner.overline).textRole(.overline)
                    Text(banner.title).font(.idol(.light, 28)).textCase(.uppercase).tracking(0.5)
                    Button(action: onTap) {
                        HStack(spacing: 10) {
                            Text(banner.actionTitle)
                            Image(systemName: "arrow.right").font(.system(size: 12, weight: .medium))
                        }
                    }
                    .buttonStyle(IdolButtonStyle(.outlineLight, height: 44))
                    .padding(.top, 6)
                }
                .foregroundStyle(Color.idolPaper)
                .padding(Spacing.screen)
                .padding(.bottom, 4)
            }
    }
}

/// Подарочная карта: тёмная колонка с текстом и фото карт справа.
struct GiftCardSection: View {
    let promo: GiftCardPromo
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                Text(promo.overline).textRole(.overline).foregroundStyle(Color.idolMuted)
                Text(promo.title).font(.idol(.light, 24)).foregroundStyle(Color.idolPaper)
                Spacer(minLength: 16)
                Button(promo.actionTitle, action: onTap)
                    .buttonStyle(IdolButtonStyle(.inverted, height: 44))
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            RemoteImage(promo.imageURL)
                .frame(width: 140)
        }
        .frame(height: 200)
        .background(Color.idolInk)
        .padding(.horizontal, Spacing.screen)
        .padding(.vertical, Spacing.section)
    }
}

/// Подписка на рассылку со скидкой.
struct SubscribeSection: View {
    let offer: SubscribeOffer
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Hairline()
            HStack(alignment: .center, spacing: 16) {
                Text(offer.headline)
                    .font(.idol(.light, 48))
                    .tracking(-1)
                Text(offer.text)
                    .font(.idol(.regular, 13))
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(Color.idolInk)
            Button(offer.actionTitle, action: onTap)
                .buttonStyle(IdolButtonStyle(.filled, fullWidth: true))
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, Spacing.section)
    }
}

/// Затемнение низа фото под белый текст.
struct BottomShade: View {
    let strength: Double

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: .black.opacity(0), location: 0.4),
                .init(color: .black.opacity(strength), location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
