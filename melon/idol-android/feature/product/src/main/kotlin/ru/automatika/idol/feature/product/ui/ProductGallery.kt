package ru.automatika.idol.feature.product.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Checkroom
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.RectangleShape
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.product.domain.ProductDetails

/**
 * Листаемая галерея на всю ширину с кнопкой «ВЕСЬ ОБРАЗ» и счётчиком.
 * Номер фото живёт в состоянии экрана: миниатюры и галерея всегда согласованы.
 */
@Composable
internal fun ProductGallery(
    product: ProductDetails,
    index: Int,
    height: Dp,
    onIndexChange: (Int) -> Unit,
    onWholeLook: (() -> Unit)?,
) {
    val pager = rememberPagerState(initialPage = index) { product.gallery.size }
    LaunchedEffect(pager) {
        snapshotFlow { pager.settledPage }.collect(onIndexChange)
    }
    LaunchedEffect(index) {
        if (pager.settledPage != index) pager.animateScrollToPage(index)
    }

    Box(
        Modifier
            .fillMaxWidth()
            .height(height)
            .semantics { contentDescription = "Фото товара ${index + 1} из ${product.gallery.size}" },
    ) {
        HorizontalPager(pager, Modifier.fillMaxSize(), key = { it }) { page ->
            RemoteImage(product.gallery[page], Modifier.fillMaxSize(), alignment = Alignment.TopCenter)
        }
        Row(
            modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth().padding(16.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (onWholeLook != null) {
                Row(
                    modifier = Modifier
                        .height(32.dp)
                        .background(IdolColors.Paper)
                        .clickable(role = Role.Button, onClick = onWholeLook)
                        .padding(horizontal = 12.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(Icons.Outlined.Checkroom, null, tint = IdolColors.Ink, modifier = Modifier.size(16.dp))
                    IdolText("Весь образ", TextRole.Tag, color = IdolColors.Ink)
                }
            }
            Spacer(Modifier.weight(1f))
            IdolText(
                text = "${index + 1} / ${product.gallery.size}",
                style = idolFont(FontWeight.Medium, 11, tracking = 1f),
                color = IdolColors.Paper,
                modifier = Modifier
                    .background(Color.Black.copy(alpha = 0.35f), CircleShape)
                    .padding(horizontal = 10.dp, vertical = 5.dp),
            )
        }
    }
}

/** Полоса миниатюр под галереей. */
@Composable
internal fun ProductThumbnails(gallery: List<String>, selected: Int, onSelect: (Int) -> Unit) {
    LazyRow(
        modifier = Modifier.padding(vertical = 12.dp),
        contentPadding = PaddingValues(horizontal = Spacing.Screen),
        horizontalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        itemsIndexed(gallery) { offset, url ->
            val isSelected = offset == selected
            RemoteImage(
                url = url,
                modifier = Modifier
                    .size(38.dp, 50.dp)
                    .alpha(if (isSelected) 1f else 0.7f)
                    .border(1.5.dp, if (isSelected) IdolColors.Ink else Color.Transparent, RectangleShape)
                    .clickable(role = Role.Button, onClickLabel = "Фото ${offset + 1}") { onSelect(offset) },
            )
        }
    }
}
