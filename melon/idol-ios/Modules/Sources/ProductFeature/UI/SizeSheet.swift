import DesignSystem
import SwiftUI

/// Шторка выбора размера с таблицей обмеров.
struct SizeSheet: View {
    let product: ProductDetails
    let state: ProductState
    let send: (ProductEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            table
            fitNote
            confirmButton
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, 28)
        .padding(.bottom, 12)
        .foregroundStyle(Color.idolInk)
        .presentationDetents([.height(580)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(20)
        .presentationBackground(Color.idolPaper)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Выберите размер").textRole(.section)
                Text("Все размеры указаны в см, рост — \(product.measurements.modelHeight) см")
                    .textRole(.caption)
                    .foregroundStyle(Color.idolMuted)
            }
            Spacer()
            Button { send(.sizeSheetDismissed) } label: {
                Image(systemName: "xmark").font(.system(size: 15)).frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Закрыть")
        }
    }

    private var table: some View {
        VStack(spacing: 0) {
            row(["INT", "RU", "Грудь", "Талия", "Бёдра"], trailing: Text("Наличие"), style: .header)
            ForEach(product.sizes) { size in
                let isSelected = size.id == state.selectedSize
                Button { send(.sizeTapped(size.id)) } label: {
                    row(
                        [size.id, size.ru, "\(size.chest)", "\(size.waist)", "\(size.hips)"],
                        trailing: availability(size, isSelected: isSelected),
                        style: isSelected ? .selected : (size.isAvailable ? .regular : .soldOut)
                    )
                }
                .buttonStyle(.plain)
                .disabled(!size.isAvailable && state.restockRequests.contains(size.id))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private enum RowStyle {
        case header, regular, selected, soldOut
    }

    private func row(_ cells: [String], trailing: some View, style: RowStyle) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(cells.enumerated()), id: \.offset) { offset, cell in
                Text(cell)
                    .font(style == .header ? .idol(.semibold, 9) : .idol(offset == 0 ? .semibold : .regular, 13))
                    .tracking(style == .header ? 1 : 0)
                    .textCase(.uppercase)
                    .frame(width: offset == 0 ? 40 : 46, alignment: .leading)
            }
            Spacer(minLength: 0)
            trailing
        }
        .padding(.horizontal, 12)
        .frame(height: style == .header ? 34 : 46)
        .foregroundStyle(foreground(style))
        .background(style == .selected ? Color.idolInk : .clear)
        .overlay(alignment: .bottom) { if style != .selected { Hairline() } }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func availability(_ size: SizeOption, isSelected: Bool) -> some View {
        if isSelected {
            Label("Выбран", systemImage: "checkmark").font(.idol(.semibold, 11))
        } else if size.isAvailable {
            Text("В наличии").font(.idol(.regular, 11))
        } else if state.restockRequests.contains(size.id) {
            Label("Сообщим", systemImage: "checkmark").font(.idol(.medium, 11))
        } else {
            Button("Сообщить") { send(.restockTapped(size: size.id)) }
                .font(.idol(.semibold, 11))
                .underline()
                .buttonStyle(.plain)
                .foregroundStyle(Color.idolInk)
        }
    }

    private func foreground(_ style: RowStyle) -> Color {
        switch style {
        case .header: .idolMuted
        case .regular: .idolInk
        case .selected: .idolPaper
        case .soldOut: .idolMuted
        }
    }

    private var fitNote: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "ruler").font(.system(size: 15))
            Text(product.fitNote).font(.idol(.regular, 12)).lineSpacing(3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.idolMist)
    }

    private var confirmButton: some View {
        Button { send(.sheetConfirmTapped) } label: {
            HStack {
                Text(state.selectedSize.map { "В корзину · размер \($0)" } ?? "Выберите размер")
                Spacer()
                Text(PriceFormat.rubles(total)).font(.idol(.semibold, 14)).tracking(0)
            }
        }
        .buttonStyle(IdolButtonStyle(.filled, height: 52, fullWidth: true))
        .disabled(state.selectedSize == nil)
    }

    private var total: Int {
        state.pendingPurchase == .wholeLook ? (product.wholeLook?.total ?? product.price) : product.price
    }
}
