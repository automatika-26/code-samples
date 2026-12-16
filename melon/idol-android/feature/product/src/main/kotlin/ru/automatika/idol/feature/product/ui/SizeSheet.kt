package ru.automatika.idol.feature.product.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.outlined.Straighten
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.PriceFormat
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.Hairline
import ru.automatika.idol.designsystem.components.IdolButton
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.product.domain.ProductDetails
import ru.automatika.idol.feature.product.domain.SizeOption
import ru.automatika.idol.feature.product.presentation.ProductEvent
import ru.automatika.idol.feature.product.presentation.ProductState

/** Шторка выбора размера с таблицей обмеров. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun SizeSheet(product: ProductDetails, state: ProductState, send: (ProductEvent) -> Unit) {
    ModalBottomSheet(
        onDismissRequest = { send(ProductEvent.SizeSheetDismissed) },
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        shape = RoundedCornerShape(topStart = 20.dp, topEnd = 20.dp),
        containerColor = IdolColors.Paper,
        contentColor = IdolColors.Ink,
    ) {
        Column(
            modifier = Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, top = 8.dp, bottom = 12.dp),
            verticalArrangement = Arrangement.spacedBy(18.dp),
        ) {
            Header(product, onClose = { send(ProductEvent.SizeSheetDismissed) })
            SizeTable(product, state, send)
            FitNote(product.fitNote)
            ConfirmButton(product, state, send)
        }
    }
}

@Composable
private fun Header(product: ProductDetails, onClose: () -> Unit) {
    Row(verticalAlignment = Alignment.Top) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            IdolText("Выберите размер", TextRole.Section, color = IdolColors.Ink)
            IdolText(
                "Все размеры указаны в см, рост — ${product.measurements.modelHeight} см",
                TextRole.Caption,
                color = IdolColors.Muted,
            )
        }
        Box(
            Modifier.size(32.dp).clickable(role = Role.Button, onClickLabel = "Закрыть", onClick = onClose),
            contentAlignment = Alignment.Center,
        ) {
            Icon(Icons.Filled.Close, contentDescription = "Закрыть", tint = IdolColors.Ink, modifier = Modifier.size(18.dp))
        }
    }
}

private enum class RowStyle { Header, Regular, Selected, SoldOut }

private val ColumnWidths: List<Dp> = listOf(40.dp, 46.dp, 46.dp, 46.dp, 46.dp)

@Composable
private fun SizeTable(product: ProductDetails, state: ProductState, send: (ProductEvent) -> Unit) {
    Column {
        TableRow(listOf("INT", "RU", "Грудь", "Талия", "Бёдра"), RowStyle.Header) {
            IdolText("Наличие", idolFont(FontWeight.SemiBold, 9, tracking = 1f), uppercase = true, color = IdolColors.Muted)
        }
        product.sizes.forEach { size ->
            val isSelected = size.id == state.selectedSize
            val style = when {
                isSelected -> RowStyle.Selected
                size.isAvailable -> RowStyle.Regular
                else -> RowStyle.SoldOut
            }
            TableRow(
                cells = listOf(size.id, size.ru, "${size.chest}", "${size.waist}", "${size.hips}"),
                style = style,
                modifier = Modifier.selectable(
                    selected = isSelected,
                    enabled = size.isAvailable,
                    role = Role.RadioButton,
                    onClick = { send(ProductEvent.SizeTapped(size.id)) },
                ),
            ) {
                Availability(size, isSelected, isRestockRequested = size.id in state.restockRequests) {
                    send(ProductEvent.RestockTapped(size.id))
                }
            }
        }
    }
}

@Composable
private fun TableRow(
    cells: List<String>,
    style: RowStyle,
    modifier: Modifier = Modifier,
    trailing: @Composable () -> Unit,
) {
    val foreground = when (style) {
        RowStyle.Header, RowStyle.SoldOut -> IdolColors.Muted
        RowStyle.Regular -> IdolColors.Ink
        RowStyle.Selected -> IdolColors.Paper
    }
    Column(modifier.background(if (style == RowStyle.Selected) IdolColors.Ink else Color.Transparent)) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(if (style == RowStyle.Header) 34.dp else 46.dp)
                .padding(horizontal = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            cells.forEachIndexed { index, cell ->
                val textStyle = when {
                    style == RowStyle.Header -> idolFont(FontWeight.SemiBold, 9, tracking = 1f)
                    index == 0 -> idolFont(FontWeight.SemiBold, 13)
                    else -> idolFont(FontWeight.Normal, 13)
                }
                IdolText(cell, textStyle, uppercase = true, color = foreground, modifier = Modifier.width(ColumnWidths[index]))
            }
            Spacer(Modifier.weight(1f))
            trailing()
        }
        if (style != RowStyle.Selected) Hairline()
    }
}

@Composable
private fun Availability(size: SizeOption, isSelected: Boolean, isRestockRequested: Boolean, onRestock: () -> Unit) {
    when {
        isSelected -> Label("Выбран", IdolColors.Paper, FontWeight.SemiBold)
        size.isAvailable -> IdolText("В наличии", idolFont(FontWeight.Normal, 11), color = IdolColors.Ink)
        isRestockRequested -> Label("Сообщим", IdolColors.Muted, FontWeight.Medium)
        else -> IdolText(
            text = "Сообщить",
            style = idolFont(FontWeight.SemiBold, 11).copy(textDecoration = TextDecoration.Underline),
            color = IdolColors.Ink,
            modifier = Modifier.clickable(role = Role.Button, onClick = onRestock).padding(vertical = 8.dp),
        )
    }
}

@Composable
private fun Label(text: String, color: Color, weight: FontWeight) {
    Row(horizontalArrangement = Arrangement.spacedBy(4.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(Icons.Filled.Check, null, tint = color, modifier = Modifier.size(13.dp))
        IdolText(text, idolFont(weight, 11), color = color)
    }
}

@Composable
private fun FitNote(text: String) {
    Row(
        modifier = Modifier.fillMaxWidth().background(IdolColors.Mist).padding(14.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Icon(Icons.Outlined.Straighten, null, tint = IdolColors.Ink, modifier = Modifier.size(18.dp))
        IdolText(text, idolFont(FontWeight.Normal, 12, lineHeight = 17.sp), color = IdolColors.Ink)
    }
}

@Composable
private fun ConfirmButton(product: ProductDetails, state: ProductState, send: (ProductEvent) -> Unit) {
    val total = if (state.pendingPurchase == ProductState.Purchase.WholeLook) {
        product.wholeLook?.total ?: product.price
    } else {
        product.price
    }
    IdolButton(
        onClick = { send(ProductEvent.SheetConfirmTapped) },
        height = 52.dp,
        fullWidth = true,
        enabled = state.selectedSize != null,
    ) {
        IdolText(state.selectedSize?.let { "В корзину · размер $it" } ?: "Выберите размер", TextRole.Button)
        Spacer(Modifier.weight(1f))
        IdolText(PriceFormat.rubles(total), idolFont(FontWeight.SemiBold, 14))
    }
}
