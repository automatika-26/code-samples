package ru.automatika.idol.feature.product.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.RectangleShape
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.PriceFormat
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.IdolButton
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.product.domain.ProductDetails
import ru.automatika.idol.feature.product.presentation.ProductEvent
import ru.automatika.idol.feature.product.presentation.ProductState

/** Закреплённая панель покупки: избранное и «ДОБАВИТЬ В КОРЗИНУ · цена». */
@Composable
internal fun PurchaseBar(product: ProductDetails, state: ProductState, send: (ProductEvent) -> Unit) {
    val isAdding = state.cartStatus == ProductState.CartStatus.Adding
    Row(
        modifier = Modifier
            .shadow(12.dp, RectangleShape, ambientColor = IdolColors.Ink.copy(alpha = 0.06f), spotColor = IdolColors.Ink.copy(alpha = 0.06f))
            .background(IdolColors.Paper)
            .navigationBarsPadding()
            .padding(start = Spacing.Screen, end = Spacing.Screen, top = 10.dp, bottom = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(52.dp)
                .border(1.dp, IdolColors.Ink, RectangleShape)
                .clickable(role = Role.Button) { send(ProductEvent.FavoriteToggled) },
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                imageVector = if (state.isFavorite) Icons.Filled.Favorite else Icons.Outlined.FavoriteBorder,
                contentDescription = if (state.isFavorite) "Убрать из избранного" else "В избранное",
                tint = if (state.isFavorite) IdolColors.Sale else IdolColors.Ink,
                modifier = Modifier.size(20.dp),
            )
        }
        IdolButton(
            onClick = { send(ProductEvent.AddToCartTapped) },
            height = 52.dp,
            enabled = !isAdding,
            modifier = Modifier.weight(1f),
        ) {
            IdolText("Добавить в корзину", TextRole.Button)
            Spacer(Modifier.weight(1f))
            if (isAdding) {
                CircularProgressIndicator(color = LocalContentColor.current, strokeWidth = 1.5.dp, modifier = Modifier.size(18.dp))
            } else {
                IdolText(PriceFormat.rubles(product.price), idolFont(FontWeight.SemiBold, 14))
            }
        }
    }
}

