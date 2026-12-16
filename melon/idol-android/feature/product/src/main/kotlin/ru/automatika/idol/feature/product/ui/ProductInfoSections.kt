package ru.automatika.idol.feature.product.ui

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.selection.selectable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.Bolt
import androidx.compose.material.icons.outlined.CardGiftcard
import androidx.compose.material.icons.outlined.Height
import androidx.compose.material.icons.outlined.Inventory2
import androidx.compose.material.icons.outlined.KeyboardDoubleArrowUp
import androidx.compose.material.icons.outlined.LocalShipping
import androidx.compose.material.icons.outlined.LocationOn
import androidx.compose.material.icons.outlined.Storefront
import androidx.compose.material.icons.outlined.Straighten
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.RectangleShape
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.PriceFormat
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.Hairline
import ru.automatika.idol.designsystem.components.IdolButton
import ru.automatika.idol.designsystem.components.IdolButtonKind
import ru.automatika.idol.designsystem.components.PriceRow
import ru.automatika.idol.designsystem.components.ProductCardModel
import ru.automatika.idol.designsystem.components.ProductRail
import ru.automatika.idol.designsystem.components.SectionHeader
import ru.automatika.idol.designsystem.components.TagChip
import ru.automatika.idol.designsystem.components.TagChipKind
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.product.domain.Delivery
import ru.automatika.idol.feature.product.domain.DeliveryOption
import ru.automatika.idol.feature.product.domain.Feature
import ru.automatika.idol.feature.product.domain.InfoSection
import ru.automatika.idol.feature.product.domain.Measurements
import ru.automatika.idol.feature.product.domain.ProductDetails
import ru.automatika.idol.feature.product.domain.SizeOption
import ru.automatika.idol.feature.product.domain.WholeLook
import ru.automatika.idol.feature.product.presentation.ProductEvent

private val SectionPadding = Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, top = Spacing.Section)

/** Отметки, название, цены, артикул и бонусы. */
@Composable
internal fun ProductInfoSection(product: ProductDetails) {
    Column(
        modifier = Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, top = 8.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            if (product.isNew) TagChip("Новинка")
            product.discountPercent?.let { TagChip(PriceFormat.discount(it), kind = TagChipKind.Sale) }
        }
        IdolText(product.name, TextRole.Title, color = IdolColors.Ink, modifier = Modifier.semantics { heading() })
        Row(verticalAlignment = Alignment.Bottom) {
            PriceRow(current = product.price, old = product.oldPrice, currentRole = TextRole.PriceLarge)
            Spacer(Modifier.weight(1f))
            IdolText("Арт. ${product.article}", TextRole.Caption, color = IdolColors.Muted)
        }
        Row(
            modifier = Modifier
                .padding(top = 4.dp)
                .fillMaxWidth()
                .height(44.dp)
                .background(IdolColors.Mist)
                .padding(horizontal = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(Icons.Outlined.CardGiftcard, null, tint = IdolColors.Ink, modifier = Modifier.size(17.dp))
            IdolText("Начислим ${product.bonusPoints} бонусов за покупку", idolFont(FontWeight.Normal, 13), color = IdolColors.Ink)
        }
    }
}

/** Цвет, сетка размеров, подсказка о закончившихся размерах и наличие в магазинах. */
@Composable
internal fun SizeSelectorSection(product: ProductDetails, selectedSize: String?, send: (ProductEvent) -> Unit) {
    Column(
        modifier = Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, top = 28.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            IdolText("Цвет:", TextRole.Overline, color = IdolColors.Ink)
            IdolText(product.colorName, TextRole.Overline, color = IdolColors.Muted)
        }
        Box(
            Modifier
                .size(38.dp)
                .border(1.5.dp, IdolColors.Ink, CircleShape)
                .padding(4.dp)
                .background(
                    Brush.linearGradient(listOf(Color(0xFFEDEDF2), Color(0xFFB9B7C2), Color(0xFFE4E2EA))),
                    CircleShape,
                )
                .clearAndSetSemantics { contentDescription = "Цвет ${product.colorName}, выбран" },
        )
        Row(Modifier.padding(top = 14.dp), verticalAlignment = Alignment.CenterVertically) {
            IdolText("Размер", TextRole.Overline, color = IdolColors.Ink, modifier = Modifier.weight(1f))
            Row(
                modifier = Modifier.clickable(role = Role.Button) { send(ProductEvent.SizeGuideTapped) },
                horizontalArrangement = Arrangement.spacedBy(6.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(Icons.Outlined.Straighten, null, tint = IdolColors.Ink, modifier = Modifier.size(17.dp))
                IdolText("Таблица размеров", idolFont(FontWeight.Medium, 12), color = IdolColors.Ink)
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            product.sizes.forEach { size ->
                SizeCell(size, isSelected = size.id == selectedSize, modifier = Modifier.weight(1f)) {
                    send(ProductEvent.SizeTapped(size.id))
                }
            }
        }
        product.soldOutHint?.let { IdolText(it, TextRole.Caption, color = IdolColors.Muted) }

        Column(Modifier.padding(top = 10.dp)) {
            Hairline()
            Row(
                modifier = Modifier.fillMaxWidth().height(56.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(Icons.Outlined.LocationOn, null, tint = IdolColors.Ink, modifier = Modifier.size(19.dp))
                IdolText(
                    "В наличии в ${product.storesCount} магазинах",
                    idolFont(FontWeight.Medium, 13),
                    color = IdolColors.Ink,
                    modifier = Modifier.weight(1f),
                )
                Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, null, tint = IdolColors.Ink, modifier = Modifier.size(18.dp))
            }
            Hairline()
        }
    }
}

@Composable
private fun SizeCell(size: SizeOption, isSelected: Boolean, modifier: Modifier, onTap: () -> Unit) {
    val foreground = when {
        isSelected -> IdolColors.Paper
        size.isAvailable -> IdolColors.Ink
        else -> IdolColors.Muted.copy(alpha = 0.7f)
    }
    val background = when {
        isSelected -> IdolColors.Ink
        size.isAvailable -> IdolColors.Paper
        else -> IdolColors.Mist
    }
    Column(
        modifier = modifier
            .heightIn(min = 56.dp)
            .background(background)
            .then(if (size.isAvailable && !isSelected) Modifier.border(1.dp, IdolColors.Ink, RectangleShape) else Modifier)
            .selectable(selected = isSelected, enabled = size.isAvailable, role = Role.RadioButton, onClick = onTap)
            .semantics {
                contentDescription = "Размер ${size.id}, российский ${size.ru}" + if (size.isAvailable) "" else ", нет в наличии"
            }
            .padding(vertical = 10.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(2.dp, Alignment.CenterVertically),
    ) {
        IdolText(size.id, idolFont(FontWeight.SemiBold, 13), color = foreground)
        IdolText(size.ru, idolFont(FontWeight.Normal, 10), color = foreground.copy(alpha = foreground.alpha * 0.7f))
    }
}

/** Способы доставки в рамке. */
@Composable
internal fun DeliverySection(delivery: Delivery) {
    Column(SectionPadding, verticalArrangement = Arrangement.spacedBy(16.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IdolText("Доставка", TextRole.Section, color = IdolColors.Ink, modifier = Modifier.weight(1f))
            IdolText(delivery.region, idolFont(FontWeight.Medium, 12), color = IdolColors.Ink)
            Icon(Icons.Filled.KeyboardArrowDown, null, tint = IdolColors.Ink, modifier = Modifier.padding(start = 4.dp).size(16.dp))
        }
        Column(Modifier.border(1.dp, IdolColors.Line, RectangleShape)) {
            delivery.options.forEachIndexed { index, option ->
                if (index > 0) Hairline()
                DeliveryRow(option)
            }
        }
    }
}

@Composable
private fun DeliveryRow(option: DeliveryOption) {
    val icon = when (option.kind) {
        DeliveryOption.Kind.Courier -> Icons.Outlined.LocalShipping
        DeliveryOption.Kind.Express -> Icons.Outlined.Bolt
        DeliveryOption.Kind.PickupPoint -> Icons.Outlined.Inventory2
        DeliveryOption.Kind.Store -> Icons.Outlined.Storefront
    }
    val cost = when (val cost = option.cost) {
        DeliveryOption.Cost.Free -> "Бесплатно"
        is DeliveryOption.Cost.From -> "от ${PriceFormat.rubles(cost.amount)}"
    }
    Row(
        modifier = Modifier.fillMaxWidth().height(64.dp).padding(horizontal = 16.dp).semantics(mergeDescendants = true) {},
        horizontalArrangement = Arrangement.spacedBy(14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, null, tint = IdolColors.Ink, modifier = Modifier.size(22.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
            IdolText(option.title, idolFont(FontWeight.Medium, 13), color = IdolColors.Ink)
            IdolText(option.eta, TextRole.Caption, color = IdolColors.Muted)
        }
        IdolText(cost, idolFont(FontWeight.SemiBold, 13), color = IdolColors.Ink)
    }
}

/** Описание модели и три особенности. */
@Composable
internal fun AboutSection(product: ProductDetails) {
    Column(SectionPadding, verticalArrangement = Arrangement.spacedBy(16.dp)) {
        IdolText("О модели", TextRole.Section, color = IdolColors.Ink)
        IdolText(product.description, TextRole.Body, color = IdolColors.Ink)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            product.features.forEach { feature ->
                Column(
                    modifier = Modifier
                        .weight(1f)
                        .heightIn(min = 92.dp)
                        .background(IdolColors.Mist)
                        .padding(12.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp),
                ) {
                    Icon(featureIcon(feature.icon), null, tint = IdolColors.Ink, modifier = Modifier.size(20.dp))
                    IdolText(feature.title, idolFont(FontWeight.Normal, 11, lineHeight = 15.sp), color = IdolColors.Ink)
                }
            }
        }
    }
}

private fun featureIcon(icon: Feature.Icon): ImageVector = when (icon) {
    Feature.Icon.Fabric -> Icons.Outlined.AutoAwesome
    Feature.Icon.Collar -> Icons.Outlined.KeyboardDoubleArrowUp
    Feature.Icon.Zipper -> Icons.Outlined.Height
}

/** Схема обмеров и список размеров изделия. */
@Composable
internal fun MeasurementsSection(measurements: Measurements) {
    Column(SectionPadding, verticalArrangement = Arrangement.spacedBy(18.dp)) {
        SectionHeader(
            title = "Обмеры изделия",
            trailing = "Размер ${measurements.sizeId} · рост ${measurements.modelHeight} см",
            horizontalPadding = false,
        )
        RemoteImage(
            url = measurements.diagramUrl,
            modifier = Modifier.fillMaxWidth().height(230.dp).background(IdolColors.Paper),
            contentScale = ContentScale.Fit,
        )
        Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
            measurements.rows.forEach { row ->
                Row(
                    modifier = Modifier.clearAndSetSemantics {
                        contentDescription = "${row.title}: ${row.centimeters} сантиметров"
                    },
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(Modifier.size(20.dp).background(IdolColors.Ink, CircleShape), contentAlignment = Alignment.Center) {
                        IdolText("${row.number}", idolFont(FontWeight.SemiBold, 10), color = IdolColors.Paper)
                    }
                    IdolText(row.title, idolFont(FontWeight.Normal, 13), color = IdolColors.Ink)
                    DottedLeader(Modifier.weight(1f))
                    IdolText("${row.centimeters} см", idolFont(FontWeight.SemiBold, 13), color = IdolColors.Ink)
                }
            }
        }
    }
}

@Composable
private fun DottedLeader(modifier: Modifier) {
    Canvas(modifier.height(1.dp)) {
        drawLine(
            color = IdolColors.Line,
            start = Offset(0f, size.height / 2),
            end = Offset(size.width, size.height / 2),
            strokeWidth = 1.dp.toPx(),
            pathEffect = PathEffect.dashPathEffect(floatArrayOf(1.dp.toPx(), 3.dp.toPx())),
        )
    }
}

/** Состав и уход. */
@Composable
internal fun CareSection(composition: String, care: List<String>) {
    Column(SectionPadding.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        IdolText("Состав и уход", TextRole.Section, color = IdolColors.Ink)
        IdolText(composition, idolFont(FontWeight.Medium, 14), color = IdolColors.Ink)
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            care.forEach { line ->
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
                    Box(Modifier.size(5.dp).background(IdolColors.Ink))
                    IdolText(line, idolFont(FontWeight.Normal, 13), color = IdolColors.Ink.copy(alpha = 0.8f))
                }
            }
        }
    }
}

/** Раскрывающиеся разделы: отзывы, обмен и возврат. */
@Composable
internal fun InfoAccordions(sections: List<InfoSection>, expanded: Set<String>, onToggle: (String) -> Unit) {
    Column(Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, top = 28.dp)) {
        Hairline()
        sections.forEach { section ->
            val isExpanded = section.id in expanded
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(56.dp)
                    .clickable(role = Role.Button) { onToggle(section.id) }
                    .semantics { stateDescription = if (isExpanded) "Развёрнуто" else "Свёрнуто" },
                verticalAlignment = Alignment.CenterVertically,
            ) {
                IdolText(section.title, TextRole.Button, color = IdolColors.Ink, modifier = Modifier.weight(1f))
                Icon(if (isExpanded) Icons.Filled.Remove else Icons.Filled.Add, null, tint = IdolColors.Ink, modifier = Modifier.size(18.dp))
            }
            AnimatedVisibility(isExpanded, enter = expandVertically() + fadeIn(), exit = shrinkVertically() + fadeOut()) {
                IdolText(
                    section.body,
                    TextRole.Body,
                    color = IdolColors.Ink.copy(alpha = 0.8f),
                    modifier = Modifier.padding(bottom = 18.dp),
                )
            }
            Hairline()
        }
    }
}

/** «ВЕСЬ ОБРАЗ»: фото, вещи из образа и сумма. */
@Composable
internal fun WholeLookSection(look: WholeLook, currentId: String, onAddAll: () -> Unit, modifier: Modifier = Modifier) {
    Column(modifier.then(SectionPadding), verticalArrangement = Arrangement.spacedBy(18.dp)) {
        SectionHeader(
            title = "Весь образ",
            trailing = "${look.items.size} ${if (look.items.size == 1) "вещь" else "вещи"}",
            horizontalPadding = false,
        )
        Row(Modifier.height(262.dp), horizontalArrangement = Arrangement.spacedBy(14.dp)) {
            RemoteImage(look.photoUrl, Modifier.width(150.dp).height(262.dp), alignment = Alignment.TopCenter)
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                look.items.forEach { item ->
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        RemoteImage(item.imageUrl, Modifier.size(44.dp, 58.dp), zoom = 1.16f)
                        Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
                            IdolText(item.name, TextRole.CardName, color = IdolColors.Ink, maxLines = 3)
                            PriceRow(current = item.price, old = item.oldPrice)
                            if (item.id == currentId) {
                                IdolText("Вы смотрите", TextRole.Caption, color = IdolColors.Muted)
                            }
                        }
                    }
                }
                Spacer(Modifier.weight(1f))
                Row(verticalAlignment = Alignment.Bottom) {
                    IdolText("За образ", idolFont(FontWeight.Normal, 13), color = IdolColors.Muted, modifier = Modifier.weight(1f))
                    IdolText(PriceFormat.rubles(look.total), idolFont(FontWeight.SemiBold, 17), color = IdolColors.Ink)
                }
                IdolButton(onClick = onAddAll, kind = IdolButtonKind.Outline, height = 42.dp, fullWidth = true) {
                    Icon(Icons.Filled.Add, null, modifier = Modifier.size(14.dp))
                    IdolText("Весь образ в корзину", TextRole.Button)
                }
            }
        }
    }
}

/** «Сочетается с», «Похожие». */
@Composable
internal fun RecommendationsSection(
    title: String,
    items: List<ProductCardModel>,
    onTap: (String) -> Unit,
    onFavorite: (String) -> Unit,
) {
    Column(Modifier.padding(vertical = 28.dp), verticalArrangement = Arrangement.spacedBy(20.dp)) {
        SectionHeader(title)
        ProductRail(items, onTap = onTap, onFavorite = onFavorite)
    }
}
