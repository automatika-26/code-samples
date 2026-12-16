package ru.automatika.idol.feature.home.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.outlined.NotificationsNone
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolLogo
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.IdolButton
import ru.automatika.idol.designsystem.components.IdolButtonKind
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.home.domain.HeroBanner
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.presentation.HomeEvent

/**
 * Первый экран: красная плашка с логотипом, под ней фото, которое
 * продолжает цвет студийной стены, и крупный заголовок распродажи.
 */
@Composable
internal fun HeroSection(banner: HeroBanner, send: (HomeEvent) -> Unit) {
    Column(Modifier.fillMaxWidth().background(IdolColors.Band)) {
        Row(
            modifier = Modifier
                .statusBarsPadding()
                .height(56.dp)
                .fillMaxWidth()
                .padding(horizontal = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            HeaderIcon(Icons.Outlined.Search, "Поиск") { send(HomeEvent.LinkTapped(HomeLink.Search)) }
            Box(Modifier.weight(1f), contentAlignment = Alignment.Center) {
                IdolLogo(height = 26.dp, color = IdolColors.Paper)
            }
            HeaderIcon(Icons.Outlined.NotificationsNone, "Уведомления") {
                send(HomeEvent.LinkTapped(HomeLink.Notifications))
            }
        }
        Box(Modifier.fillMaxWidth().height(458.dp)) {
            RemoteImage(banner.imageUrl, Modifier.fillMaxSize(), alignment = Alignment.TopCenter)
            Box(
                Modifier
                    .fillMaxSize()
                    .background(
                        Brush.verticalGradient(
                            0f to IdolColors.Band,
                            0.03f to IdolColors.Band.copy(alpha = 0f),
                            0.45f to Color.Black.copy(alpha = 0f),
                            1f to Color.Black.copy(alpha = 0.7f),
                        ),
                    ),
            )
            HeroContent(banner, send, Modifier.align(Alignment.BottomStart))
        }
    }
}

@Composable
private fun HeroContent(banner: HeroBanner, send: (HomeEvent) -> Unit, modifier: Modifier) {
    Column(
        modifier = modifier.padding(start = Spacing.Screen, end = Spacing.Screen, bottom = 24.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        IdolText(banner.title, TextRole.Display, color = IdolColors.Paper, modifier = Modifier.semantics { heading() })
        IdolText(banner.subtitle, idolFont(FontWeight.Normal, 14), color = IdolColors.Paper.copy(alpha = 0.85f))
        Row(Modifier.fillMaxWidth().padding(top = 14.dp), verticalAlignment = Alignment.CenterVertically) {
            IdolButton(
                text = banner.actionTitle,
                onClick = { send(HomeEvent.LinkTapped(banner.link)) },
                kind = IdolButtonKind.Inverted,
                height = 44.dp,
                trailingIcon = Icons.AutoMirrored.Filled.ArrowForward,
            )
            Spacer(Modifier.weight(1f))
            HeroPager(banner.position, banner.total)
        }
    }
}

/** «01 / 04» и полоски позиций. */
@Composable
private fun HeroPager(position: Int, total: Int) {
    Row(
        modifier = Modifier.clearAndSetSemantics { contentDescription = "Баннер $position из $total" },
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IdolText("%02d / %02d".format(position, total), idolFont(FontWeight.Medium, 11, tracking = 1.5f), color = IdolColors.Paper)
        Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
            for (index in 1..maxOf(total, 1)) {
                Box(
                    Modifier
                        .width(if (index == position) 22.dp else 10.dp)
                        .height(2.dp)
                        .clip(CircleShape)
                        .background(IdolColors.Paper.copy(alpha = if (index == position) 1f else 0.4f)),
                )
            }
        }
    }
}

@Composable
private fun HeaderIcon(icon: ImageVector, label: String, onClick: () -> Unit) {
    Box(
        Modifier.size(44.dp).clickable(role = Role.Button, onClickLabel = label, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Icon(icon, contentDescription = label, tint = IdolColors.Paper, modifier = Modifier.size(22.dp))
    }
}
