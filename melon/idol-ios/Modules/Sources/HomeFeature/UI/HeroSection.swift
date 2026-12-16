import DesignSystem
import SwiftUI

/// Первый экран: красная плашка с логотипом, под ней фото, которое
/// продолжает цвет студийной стены, и крупный заголовок распродажи.
struct HeroSection: View {
    let banner: HeroBanner
    let topInset: CGFloat
    let send: (HomeEvent) -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            photo
        }
        .background(Color.idolBand)
    }

    private var header: some View {
        HStack {
            iconButton("magnifyingglass", label: "Поиск") { send(.linkTapped(.search)) }
            Spacer()
            IdolLogo().frame(height: 26)
            Spacer()
            iconButton("bell", label: "Уведомления") { send(.linkTapped(.notifications)) }
        }
        .foregroundStyle(Color.idolPaper)
        .padding(.horizontal, 8)
        .frame(height: 56)
        .padding(.top, topInset)
    }

    private var photo: some View {
        RemoteImage(banner.imageURL, alignment: .top)
            .frame(height: 458)
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .idolBand, location: 0),
                        .init(color: .idolBand.opacity(0), location: 0.03),
                        .init(color: .black.opacity(0), location: 0.45),
                        .init(color: .black.opacity(0.7), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .bottomLeading) { content }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(banner.title)
                .textRole(.display)
                .lineSpacing(-4)
                .accessibilityAddTraits(.isHeader)
            Text(banner.subtitle)
                .font(.idol(.regular, 14))
                .opacity(0.85)
            HStack {
                Button { send(.linkTapped(banner.link)) } label: {
                    HStack(spacing: 10) {
                        Text(banner.actionTitle)
                        Image(systemName: "arrow.right").font(.system(size: 12, weight: .medium))
                    }
                }
                .buttonStyle(IdolButtonStyle(.inverted, height: 44))
                Spacer()
                HeroPager(position: banner.position, total: banner.total)
            }
            .padding(.top, 14)
        }
        .foregroundStyle(Color.idolPaper)
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, 24)
    }

    private func iconButton(_ systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .regular))
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// «01 / 04» и полоски позиций.
private struct HeroPager: View {
    let position: Int
    let total: Int

    var body: some View {
        HStack(spacing: 10) {
            Text(String(format: "%02d / %02d", position, total))
                .font(.idol(.medium, 11))
                .tracking(1.5)
            HStack(spacing: 4) {
                ForEach(1...max(total, 1), id: \.self) { index in
                    Capsule()
                        .fill(Color.idolPaper.opacity(index == position ? 1 : 0.4))
                        .frame(width: index == position ? 22 : 10, height: 2)
                }
            }
        }
        .foregroundStyle(Color.idolPaper)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Баннер \(position) из \(total)")
    }
}
