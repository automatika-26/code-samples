package ru.automatika.idol.feature.home.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.components.ProductRail
import ru.automatika.idol.designsystem.components.SectionHeader
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.ProductRailSection
import ru.automatika.idol.feature.home.presentation.HomeEvent

/** «НОВИНКИ» и другие подборки: заголовок со ссылкой «ВСЕ» и лента карточек. */
@Composable
internal fun ProductRailSectionView(rail: ProductRailSection, favorites: Set<String>, send: (HomeEvent) -> Unit) {
    Column(
        modifier = Modifier.padding(vertical = if (rail.title == null) 24.dp else Spacing.Section),
        verticalArrangement = Arrangement.spacedBy(20.dp),
    ) {
        rail.title?.let { title ->
            SectionHeader(
                title = title,
                subtitle = rail.subtitle,
                actionTitle = rail.allLink?.let { "Все" },
                onAction = rail.allLink?.let { link -> { send(HomeEvent.LinkTapped(link)) } },
            )
        }
        ProductRail(
            items = rail.products.map { it.cardModel(isFavorite = it.id in favorites) },
            onTap = { send(HomeEvent.LinkTapped(HomeLink.Product(it))) },
            onFavorite = { send(HomeEvent.FavoriteToggled(it)) },
        )
    }
}
