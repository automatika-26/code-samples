package ru.automatika.idol.designsystem.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.PriceFormat
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole

/**
 * Данные карточки товара на языке дизайн-системы.
 * Фичи переводят в них свои доменные модели — дизайн-система о доменах не знает.
 */
@Immutable
data class ProductCardModel(
    val id: String,
    val imageUrl: String?,
    val name: String,
    val price: Int,
    val oldPrice: Int? = null,
    val discountPercent: Int? = null,
    val tag: String? = null,
    val isFavorite: Boolean = false,
)

enum class ProductCardStyle { Light, Dark }

/**
 * Карточка из каталога: фото на сером фоне, скидка, отметка, избранное,
 * название в две-три строки и цена, прижатая к низу — цены в ряду стоят на одной линии.
 */
@Composable
fun ProductCard(
    model: ProductCardModel,
    onTap: () -> Unit,
    modifier: Modifier = Modifier,
    width: Dp = 164.dp,
    style: ProductCardStyle = ProductCardStyle.Light,
    onFavorite: (() -> Unit)? = null,
) {
    val textColor = if (style == ProductCardStyle.Dark) IdolColors.Paper else IdolColors.Ink
    Column(
        modifier = modifier
            .width(width)
            .clickable(role = Role.Button, onClick = onTap),
    ) {
        Box(Modifier.size(width, width * 1.32f)) {
            RemoteImage(model.imageUrl, Modifier.fillMaxSize(), zoom = 1.16f)
            Column(Modifier.padding(8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                model.discountPercent?.let { IdolText(PriceFormat.discount(it), TextRole.Tag, color = IdolColors.Sale) }
                model.tag?.let { IdolText(it, TextRole.Tag, color = IdolColors.Ink) }
            }
            if (onFavorite != null) {
                Box(
                    modifier = Modifier
                        .align(Alignment.TopEnd)
                        .size(40.dp)
                        .clickable(role = Role.Button, onClick = onFavorite),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = if (model.isFavorite) Icons.Filled.Favorite else Icons.Outlined.FavoriteBorder,
                        contentDescription = if (model.isFavorite) "Убрать из избранного" else "В избранное",
                        tint = if (model.isFavorite) IdolColors.Sale else IdolColors.Ink,
                        modifier = Modifier.size(19.dp),
                    )
                }
            }
        }
        IdolText(
            text = model.name,
            role = TextRole.CardName,
            color = textColor,
            maxLines = 3,
            modifier = Modifier.padding(top = 14.dp),
        )
        Spacer(Modifier.weight(1f).heightIn(min = 12.dp))
        PriceRow(current = model.price, old = model.oldPrice, tint = textColor)
    }
}

/**
 * Горизонтальная лента карточек. Высота ряда — по самой высокой карточке:
 * у карточек с коротким названием цена опускается на общую линию.
 */
@Composable
fun ProductRail(
    items: List<ProductCardModel>,
    onTap: (String) -> Unit,
    modifier: Modifier = Modifier,
    cardWidth: Dp = 164.dp,
    style: ProductCardStyle = ProductCardStyle.Light,
    contentPadding: PaddingValues = PaddingValues(horizontal = Spacing.Screen),
    onFavorite: ((String) -> Unit)? = null,
) {
    Row(
        modifier = modifier
            .horizontalScroll(rememberScrollState())
            .padding(contentPadding)
            .height(IntrinsicSize.Max),
        horizontalArrangement = Arrangement.spacedBy(Spacing.Card),
    ) {
        items.forEach { item ->
            ProductCard(
                model = item,
                onTap = { onTap(item.id) },
                width = cardWidth,
                style = style,
                onFavorite = onFavorite?.let { callback -> { callback(item.id) } },
                modifier = Modifier.fillMaxHeight(),
            )
        }
    }
}
