package ru.automatika.idol.feature.home.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.PriceFormat
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.ProductCardStyle
import ru.automatika.idol.designsystem.components.ProductRail
import ru.automatika.idol.designsystem.components.SectionHeader
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.Lookbook
import ru.automatika.idol.feature.home.presentation.HomeEvent

/** Тёмный блок съёмки: заголовок, большое фото с отметкой товара и вещи из кадра. */
@Composable
internal fun LookbookSection(lookbook: Lookbook, send: (HomeEvent) -> Unit) {
    Column(Modifier.fillMaxWidth().background(IdolColors.Ink)) {
        Column(
            modifier = Modifier.padding(start = Spacing.Screen, end = Spacing.Screen, top = Spacing.Section, bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            IdolText(lookbook.overline, TextRole.Overline, color = IdolColors.Muted)
            IdolText(lookbook.title, idolFont(FontWeight.Light, 28, tracking = 0.5f), uppercase = true, color = IdolColors.Paper)
            IdolText(lookbook.subtitle, TextRole.Body, color = IdolColors.Paper.copy(alpha = 0.75f))
        }
        Box(Modifier.fillMaxWidth().height(500.dp)) {
            RemoteImage(lookbook.imageUrl, Modifier.fillMaxSize(), alignment = Alignment.TopCenter)
            Column(
                modifier = Modifier
                    .align(Alignment.Center)
                    .offset(x = 70.dp, y = (-40).dp)
                    .background(IdolColors.Paper.copy(alpha = 0.94f))
                    .clickable(role = Role.Button) { send(HomeEvent.LinkTapped(HomeLink.Product(lookbook.featured.id))) }
                    .padding(horizontal = 12.dp, vertical = 9.dp),
                verticalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                IdolText(lookbook.featured.name, TextRole.CardName, color = IdolColors.Ink)
                IdolText(PriceFormat.rubles(lookbook.featured.price), TextRole.Price, color = IdolColors.Sale)
            }
        }
        SectionHeader(
            title = lookbook.shootTitle,
            trailing = "${lookbook.products.size} ${RussianPlural.models(lookbook.products.size)}",
            tint = IdolColors.Paper,
            modifier = Modifier.padding(top = 28.dp),
        )
        ProductRail(
            items = lookbook.products.map { it.cardModel(isFavorite = false) },
            onTap = { send(HomeEvent.LinkTapped(HomeLink.Product(it))) },
            cardWidth = 124.dp,
            style = ProductCardStyle.Dark,
            modifier = Modifier.padding(top = 20.dp, bottom = Spacing.Section),
        )
    }
}

internal object RussianPlural {
    /** «1 модель», «3 модели», «8 моделей». */
    fun models(count: Int): String {
        val mod100 = count % 100
        val mod10 = count % 10
        return when {
            mod100 in 11..14 -> "моделей"
            mod10 == 1 -> "модель"
            mod10 in 2..4 -> "модели"
            else -> "моделей"
        }
    }
}
