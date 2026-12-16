import DesignSystem
import SwiftUI

/// Листаемая галерея на всю ширину с кнопкой «ВЕСЬ ОБРАЗ» и счётчиком.
struct ProductGallery: View {
    let product: ProductDetails
    @Binding var index: Int
    let height: CGFloat
    let onWholeLook: (() -> Void)?

    var body: some View {
        TabView(selection: $index) {
            ForEach(Array(product.gallery.enumerated()), id: \.offset) { offset, url in
                RemoteImage(url, alignment: .top)
                    .tag(offset)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: height)
        .overlay(alignment: .bottom) { bottomBar }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Фото товара \(index + 1) из \(product.gallery.count)")
    }

    private var bottomBar: some View {
        HStack {
            if let onWholeLook {
                Button(action: onWholeLook) {
                    HStack(spacing: 8) {
                        Image(systemName: "hanger").font(.system(size: 12))
                        Text("Весь образ").textRole(.tag)
                    }
                    .foregroundStyle(Color.idolInk)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(Color.idolPaper)
                }
                .buttonStyle(.plain)
            }
            Spacer()
            Text("\(index + 1) / \(product.gallery.count)")
                .font(.idol(.medium, 11))
                .tracking(1)
                .foregroundStyle(Color.idolPaper)
                .padding(.horizontal, 10)
                .frame(height: 26)
                .background(Color.black.opacity(0.35), in: Capsule())
        }
        .padding(16)
    }
}

/// Полоса миниатюр под галереей.
struct ProductThumbnails: View {
    let gallery: [URL]
    let selected: Int
    let onSelect: (Int) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 6) {
                ForEach(Array(gallery.enumerated()), id: \.offset) { offset, url in
                    Button { onSelect(offset) } label: {
                        RemoteImage(url)
                            .frame(width: 38, height: 50)
                            .overlay {
                                Rectangle().strokeBorder(offset == selected ? Color.idolInk : .clear, lineWidth: 1.5)
                            }
                            .opacity(offset == selected ? 1 : 0.7)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Фото \(offset + 1)")
                }
            }
            .padding(.horizontal, Spacing.screen)
        }
        .scrollIndicators(.hidden)
        .padding(.vertical, 12)
    }
}
