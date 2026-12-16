import DesignSystem
import SwiftUI

/// Отметки, название, цены, артикул и бонусы.
struct ProductInfoSection: View {
    let product: ProductDetails

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                if product.isNew { TagChip("Новинка") }
                if let discount = product.discountPercent { TagChip(PriceFormat.discount(discount), kind: .sale) }
            }
            Text(product.name)
                .textRole(.title)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .firstTextBaseline) {
                PriceRow(current: product.price, old: product.oldPrice, currentRole: .priceLarge)
                Spacer()
                Text("Арт. \(product.article)")
                    .textRole(.caption)
                    .foregroundStyle(Color.idolMuted)
            }
            HStack(spacing: 10) {
                Image(systemName: "gift").font(.system(size: 14))
                Text("Начислим \(product.bonusPoints) бонусов за покупку").font(.idol(.regular, 13))
                Spacer()
            }
            .foregroundStyle(Color.idolInk)
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(Color.idolMist)
            .padding(.top, 4)
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, 8)
    }
}

/// Цвет, сетка размеров, подсказка о закончившихся размерах и наличие в магазинах.
struct SizeSelectorSection: View {
    let product: ProductDetails
    let selectedSize: String?
    let send: (ProductEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text("Цвет:").textRole(.overline).foregroundStyle(Color.idolInk)
                Text(product.colorName).textRole(.overline).foregroundStyle(Color.idolMuted)
            }
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xEDEDF2), Color(hex: 0xB9B7C2), Color(hex: 0xE4E2EA)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 30, height: 30)
                .padding(4)
                .overlay { Circle().strokeBorder(Color.idolInk, lineWidth: 1.5) }
                .accessibilityLabel("Цвет \(product.colorName), выбран")

            HStack {
                Text("Размер").textRole(.overline).foregroundStyle(Color.idolInk)
                Spacer()
                Button { send(.sizeGuideTapped) } label: {
                    Label("Таблица размеров", systemImage: "ruler")
                        .font(.idol(.medium, 12))
                        .foregroundStyle(Color.idolInk)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 14)

            HStack(spacing: 8) {
                ForEach(product.sizes) { size in
                    SizeCell(size: size, isSelected: size.id == selectedSize) { send(.sizeTapped(size.id)) }
                }
            }
            if let hint = product.soldOutHint {
                Text(hint).textRole(.caption).foregroundStyle(Color.idolMuted)
            }

            HStack(spacing: 12) {
                Image(systemName: "mappin.and.ellipse").font(.system(size: 16))
                Text("В наличии в \(product.storesCount) магазинах").font(.idol(.medium, 13))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13))
            }
            .foregroundStyle(Color.idolInk)
            .frame(height: 56)
            .overlay(alignment: .top) { Hairline() }
            .overlay(alignment: .bottom) { Hairline() }
            .padding(.top, 10)
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, 28)
    }
}

private struct SizeCell: View {
    let size: SizeOption
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text(size.id).font(.idol(.semibold, 13))
                Text(size.ru).font(.idol(.regular, 10)).opacity(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(foreground)
            .background(background)
            .overlay { if size.isAvailable && !isSelected { Rectangle().strokeBorder(Color.idolInk, lineWidth: 1) } }
        }
        .buttonStyle(.plain)
        .disabled(!size.isAvailable)
        .accessibilityLabel("Размер \(size.id), российский \(size.ru)\(size.isAvailable ? "" : ", нет в наличии")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var foreground: Color {
        if isSelected { return .idolPaper }
        return size.isAvailable ? .idolInk : Color.idolMuted.opacity(0.7)
    }

    private var background: Color {
        if isSelected { return .idolInk }
        return size.isAvailable ? .idolPaper : .idolMist
    }
}

/// Способы доставки в рамке.
struct DeliverySection: View {
    let delivery: Delivery

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Доставка").textRole(.section)
                Spacer()
                HStack(spacing: 6) {
                    Text(delivery.region).font(.idol(.medium, 12))
                    Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
                }
            }
            VStack(spacing: 0) {
                ForEach(Array(delivery.options.enumerated()), id: \.element.id) { offset, option in
                    if offset > 0 { Hairline() }
                    DeliveryRow(option: option)
                }
            }
            .overlay { Rectangle().strokeBorder(Color.idolLine, lineWidth: 1) }
        }
        .foregroundStyle(Color.idolInk)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.section)
    }
}

private struct DeliveryRow: View {
    let option: DeliveryOption

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 17)).frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(option.title).font(.idol(.medium, 13))
                Text(option.eta).textRole(.caption).foregroundStyle(Color.idolMuted)
            }
            Spacer()
            Text(cost).font(.idol(.semibold, 13))
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .accessibilityElement(children: .combine)
    }

    private var icon: String {
        switch option.kind {
        case .courier: "truck.box"
        case .express: "bolt"
        case .pickupPoint: "shippingbox"
        case .store: "storefront"
        }
    }

    private var cost: String {
        switch option.cost {
        case .free: "Бесплатно"
        case .from(let amount): "от \(PriceFormat.rubles(amount))"
        }
    }
}

/// Описание модели и три особенности.
struct AboutSection: View {
    let product: ProductDetails

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("О модели").textRole(.section)
            Text(product.description).textRole(.body)
            HStack(spacing: 8) {
                ForEach(product.features) { feature in
                    VStack(alignment: .leading, spacing: 14) {
                        Image(systemName: icon(feature.icon)).font(.system(size: 17))
                        Text(feature.title).font(.idol(.regular, 11)).lineSpacing(2)
                    }
                    .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
                    .padding(12)
                    .background(Color.idolMist)
                }
            }
        }
        .foregroundStyle(Color.idolInk)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.section)
    }

    private func icon(_ icon: Feature.Icon) -> String {
        switch icon {
        case .fabric: "sparkle"
        case .collar: "chevron.up.2"
        case .zipper: "arrow.up.and.down"
        }
    }
}

/// Схема обмеров и список размеров изделия.
struct MeasurementsSection: View {
    let measurements: Measurements

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(
                "Обмеры изделия",
                trailing: "Размер \(measurements.sizeID) · рост \(measurements.modelHeight) см"
            )
            .padding(.horizontal, -Spacing.screen)
            RemoteImage(measurements.diagramURL, contentMode: .fit)
                .frame(height: 230)
                .background(Color.idolPaper)
            VStack(spacing: 14) {
                ForEach(measurements.rows) { row in
                    HStack(spacing: 10) {
                        Text("\(row.number)")
                            .font(.idol(.semibold, 10))
                            .foregroundStyle(Color.idolPaper)
                            .frame(width: 20, height: 20)
                            .background(Color.idolInk, in: Circle())
                        Text(row.title).font(.idol(.regular, 13)).layoutPriority(1)
                        DottedLeader()
                        Text("\(row.centimeters) см").font(.idol(.semibold, 13))
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(row.title): \(row.centimeters) сантиметров")
                }
            }
        }
        .foregroundStyle(Color.idolInk)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.section)
    }
}

private struct DottedLeader: View {
    var body: some View {
        Line()
            .stroke(Color.idolLine, style: StrokeStyle(lineWidth: 1, dash: [1, 3]))
            .frame(height: 1)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.minX, y: rect.midY))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            }
        }
    }
}

/// Состав и уход.
struct CareSection: View {
    let composition: String
    let care: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Состав и уход").textRole(.section)
            Text(composition).font(.idol(.medium, 14))
            VStack(alignment: .leading, spacing: 10) {
                ForEach(care, id: \.self) { line in
                    HStack(spacing: 10) {
                        Rectangle().frame(width: 5, height: 5)
                        Text(line).font(.idol(.regular, 13)).foregroundStyle(Color.idolInk.opacity(0.8))
                    }
                }
            }
        }
        .foregroundStyle(Color.idolInk)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.section)
    }
}

/// Раскрывающиеся разделы: отзывы, обмен и возврат.
struct InfoAccordions: View {
    let sections: [InfoSection]
    let expanded: Set<String>
    let onToggle: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            ForEach(sections) { section in
                let isExpanded = expanded.contains(section.id)
                VStack(alignment: .leading, spacing: 0) {
                    Button { withAnimation(.snappy) { onToggle(section.id) } } label: {
                        HStack {
                            Text(section.title).textRole(.button)
                            Spacer()
                            Image(systemName: isExpanded ? "minus" : "plus").font(.system(size: 15))
                        }
                        .frame(height: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(isExpanded ? "Развёрнуто" : "Свёрнуто")
                    if isExpanded {
                        Text(section.body)
                            .textRole(.body)
                            .foregroundStyle(Color.idolInk.opacity(0.8))
                            .padding(.bottom, 18)
                            .transition(.opacity)
                    }
                    Hairline()
                }
                .clipped()
            }
        }
        .foregroundStyle(Color.idolInk)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, 28)
    }
}

/// «ВЕСЬ ОБРАЗ»: фото, вещи из образа и сумма.
struct WholeLookSection: View {
    let look: WholeLook
    let currentID: String
    let onAddAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader("Весь образ", trailing: "\(look.items.count) \(look.items.count == 1 ? "вещь" : "вещи")")
                .padding(.horizontal, -Spacing.screen)
            HStack(alignment: .top, spacing: 14) {
                RemoteImage(look.photoURL, alignment: .top)
                    .frame(width: 150, height: 262)
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(look.items) { item in
                        HStack(alignment: .top, spacing: 10) {
                            RemoteImage(item.imageURL, zoom: 1.16).frame(width: 44, height: 58)
                            VStack(alignment: .leading, spacing: 5) {
                                Text(item.name).textRole(.cardName).lineLimit(3).lineSpacing(2)
                                PriceRow(current: item.price, old: item.oldPrice)
                                if item.id == currentID {
                                    Text("Вы смотрите").textRole(.caption).foregroundStyle(Color.idolMuted)
                                }
                            }
                        }
                    }
                    Spacer(minLength: 0)
                    HStack(alignment: .firstTextBaseline) {
                        Text("За образ").font(.idol(.regular, 13)).foregroundStyle(Color.idolMuted)
                        Spacer()
                        Text(PriceFormat.rubles(look.total)).font(.idol(.semibold, 17))
                    }
                    Button(action: onAddAll) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus").font(.system(size: 12, weight: .medium))
                            Text("Весь образ в корзину")
                        }
                    }
                    .buttonStyle(IdolButtonStyle(.outline, height: 42, fullWidth: true))
                }
                .frame(height: 262)
            }
        }
        .foregroundStyle(Color.idolInk)
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.section)
    }
}
