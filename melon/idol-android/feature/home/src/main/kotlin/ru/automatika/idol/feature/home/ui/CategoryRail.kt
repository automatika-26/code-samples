package ru.automatika.idol.feature.home.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.RemoteImage
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.idolFont
import ru.automatika.idol.feature.home.domain.HomeCategory

/** Категории: пэкшоты в рамке и подпись, распродажа — красным. */
@Composable
internal fun CategoryRail(categories: List<HomeCategory>, onTap: (HomeCategory) -> Unit) {
    LazyRow(
        modifier = Modifier.padding(top = 20.dp),
        contentPadding = PaddingValues(horizontal = Spacing.Screen),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        items(categories, key = { it.id }) { category ->
            Column(
                modifier = Modifier.width(76.dp).clickable(role = Role.Button) { onTap(category) },
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                RemoteImage(category.imageUrl, Modifier.size(76.dp, 92.dp), zoom = 1.2f)
                IdolText(
                    text = category.title,
                    style = idolFont(FontWeight.SemiBold, 9.5f, tracking = 0.2f),
                    uppercase = true,
                    color = if (category.isSale) IdolColors.Sale else IdolColors.Ink,
                    textAlign = TextAlign.Center,
                    maxLines = 2,
                )
            }
        }
    }
}
