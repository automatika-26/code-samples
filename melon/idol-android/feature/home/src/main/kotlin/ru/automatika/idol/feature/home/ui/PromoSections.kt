package ru.automatika.idol.feature.home.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.NorthEast
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.Hairline
import ru.automatika.idol.designsystem.components.IdolButton
import ru.automatika.idol.designsystem.components.IdolButtonKind
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.home.domain.GiftCardPromo
import ru.automatika.idol.feature.home.domain.PromoBanner
import ru.automatika.idol.feature.home.domain.PromoTile
import ru.automatika.idol.feature.home.domain.SubscribeOffer

/** Две плитки «ПОДАРКИ / АКСЕССУАРЫ». */
@Composable
internal fun PromoTilesSection(tiles: List<PromoTile>, onTap: (PromoTile) -> Unit) {
    Row(
        modifier = Modifier.padding(horizontal = Spacing.Screen, vertical = Spacing.Section),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        tiles.forEach { tile ->
            Box(
                Modifier
                    .weight(1f)
                    .height(190.dp)
                    .clickable(role = Role.Button) { onTap(tile) },
            ) {
                RemoteImage(tile.imageUrl, Modifier.fillMaxSize(), alignment = Alignment.TopCenter)
                BottomShade(strength = 0.6f)
                Column(Modifier.align(Alignment.BottomStart).padding(14.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        IdolText(tile.title, TextRole.Button, color = IdolColors.Paper, modifier = Modifier.weight(1f))
                        Icon(Icons.Filled.NorthEast, null, tint = IdolColors.Paper, modifier = Modifier.size(14.dp))
                    }
                    IdolText(tile.subtitle, idolFont(FontWeight.Normal, 12), color = IdolColors.Paper.copy(alpha = 0.85f))
                }
            }
        }
    }
}

/** Большой баннер с заголовком и кнопкой-контуром: «МУЖЧИНАМ». */
@Composable
internal fun PromoBannerSection(banner: PromoBanner, onTap: () -> Unit) {
    Box(Modifier.fillMaxWidth().height(440.dp)) {
        RemoteImage(banner.imageUrl, Modifier.fillMaxSize(), alignment = Alignment.TopCenter)
        BottomShade(strength = 0.75f)
        Column(
            modifier = Modifier.align(Alignment.BottomStart).padding(start = Spacing.Screen, end = Spacing.Screen, bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            IdolText(banner.overline, TextRole.Overline, color = IdolColors.Paper)
            IdolText(banner.title, idolFont(FontWeight.Light, 28, tracking = 0.5f), uppercase = true, color = IdolColors.Paper)
            IdolButton(
                text = banner.actionTitle,
                onClick = onTap,
                kind = IdolButtonKind.OutlineLight,
                height = 44.dp,
                trailingIcon = Icons.AutoMirrored.Filled.ArrowForward,
                modifier = Modifier.padding(top = 6.dp),
            )
        }
    }
}

/** Подарочная карта: тёмная колонка с текстом и фото карт справа. */
@Composable
internal fun GiftCardSection(promo: GiftCardPromo, onTap: () -> Unit) {
    Row(
        Modifier
            .padding(horizontal = Spacing.Screen, vertical = Spacing.Section)
            .fillMaxWidth()
            .height(200.dp)
            .background(IdolColors.Ink),
    ) {
        Column(Modifier.weight(1f).fillMaxHeight().padding(20.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            IdolText(promo.overline, TextRole.Overline, color = IdolColors.Muted)
            IdolText(promo.title, idolFont(FontWeight.Light, 24, lineHeight = 29.sp), color = IdolColors.Paper)
            Spacer(Modifier.weight(1f))
            IdolButton(promo.actionTitle, onTap, kind = IdolButtonKind.Inverted, height = 44.dp)
        }
        RemoteImage(promo.imageUrl, Modifier.width(140.dp).fillMaxHeight())
    }
}

/** Подписка на рассылку со скидкой. */
@Composable
internal fun SubscribeSection(offer: SubscribeOffer, onTap: () -> Unit) {
    Column(
        modifier = Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, bottom = Spacing.Section),
        verticalArrangement = Arrangement.spacedBy(24.dp),
    ) {
        Hairline()
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(16.dp)) {
            IdolText(offer.headline, idolFont(FontWeight.Light, 48, tracking = -1f), color = IdolColors.Ink)
            IdolText(offer.text, idolFont(FontWeight.Normal, 13, lineHeight = 19.sp), color = IdolColors.Ink, modifier = Modifier.weight(1f))
        }
        IdolButton(offer.actionTitle, onTap, kind = IdolButtonKind.Filled, fullWidth = true)
    }
}

/** Затемнение низа фото под белый текст. */
@Composable
internal fun BoxScope.BottomShade(strength: Float) {
    Box(
        Modifier
            .matchParentSize()
            .background(Brush.verticalGradient(0.4f to Color.Transparent, 1f to Color.Black.copy(alpha = strength))),
    )
}
