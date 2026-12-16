package ru.automatika.idol.feature.home.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsTopHeight
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.components.ErrorStateView
import ru.automatika.idol.designsystem.components.LoadingStateView
import ru.automatika.idol.designsystem.components.ProductCardModel
import ru.automatika.idol.feature.home.HomeStore
import ru.automatika.idol.feature.home.domain.HomeFeed
import ru.automatika.idol.feature.home.domain.HomeProduct
import ru.automatika.idol.feature.home.domain.HomeSection
import ru.automatika.idol.feature.home.presentation.HomeEvent
import ru.automatika.idol.feature.home.presentation.HomeState

/**
 * Экран главной. Получает готовое хранилище и только отображает состояние;
 * каждое действие пользователя — событие в `store.send`.
 *
 * @param contentPadding место под плавающий таб-бар, его задаёт приложение.
 */
@Composable
fun HomeScreen(store: HomeStore, contentPadding: PaddingValues = PaddingValues()) {
    val state by store.state.collectAsStateWithLifecycle()
    LaunchedEffect(store) { store.send(HomeEvent.OnAppear) }

    when (val phase = state.phase) {
        HomeState.Phase.Loading -> LoadingStateView()
        is HomeState.Phase.Failed -> ErrorStateView(
            title = "Витрина недоступна",
            message = phase.message,
            onRetry = { store.send(HomeEvent.RetryTapped) },
        )
        is HomeState.Phase.Loaded -> HomeFeedView(
            feed = phase.feed,
            state = state,
            contentPadding = contentPadding,
            send = { store.send(it) },
        )
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun HomeFeedView(
    feed: HomeFeed,
    state: HomeState,
    contentPadding: PaddingValues,
    send: (HomeEvent) -> Unit,
) {
    PullToRefreshBox(
        isRefreshing = state.isRefreshing,
        onRefresh = { send(HomeEvent.RefreshPulled) },
        modifier = Modifier.fillMaxSize().background(IdolColors.Paper),
    ) {
        LazyColumn(Modifier.fillMaxSize(), contentPadding = contentPadding) {
            itemsIndexed(feed.sections, key = { index, _ -> index }, contentType = { _, section -> section::class }) { _, section ->
                SectionView(section, state, send)
            }
        }
        // Полоса цвета баннера под статус-баром: белый текст читается при любой прокрутке.
        Box(
            Modifier
                .fillMaxWidth()
                .windowInsetsTopHeight(WindowInsets.statusBars)
                .background(IdolColors.Band),
        )
    }
}

@Composable
private fun SectionView(section: HomeSection, state: HomeState, send: (HomeEvent) -> Unit) {
    when (section) {
        is HomeSection.Hero -> HeroSection(section.banner, send)
        is HomeSection.Audiences -> AudienceSwitch(section.items, state.selectedAudienceId) {
            send(HomeEvent.AudienceSelected(it))
        }
        is HomeSection.Categories -> CategoryRail(section.items) { send(HomeEvent.LinkTapped(it.link)) }
        is HomeSection.ProductRail -> ProductRailSectionView(section.rail, state.favorites, send)
        is HomeSection.Shoot -> LookbookSection(section.lookbook, send)
        is HomeSection.Tiles -> PromoTilesSection(section.items) { send(HomeEvent.LinkTapped(it.link)) }
        is HomeSection.Banner -> PromoBannerSection(section.banner) { send(HomeEvent.LinkTapped(section.banner.link)) }
        is HomeSection.GiftCard -> GiftCardSection(section.promo) { send(HomeEvent.LinkTapped(section.promo.link)) }
        is HomeSection.Subscribe -> SubscribeSection(section.offer) { send(HomeEvent.LinkTapped(section.offer.link)) }
    }
}

internal fun HomeProduct.cardModel(isFavorite: Boolean) = ProductCardModel(
    id = id,
    imageUrl = imageUrl,
    name = name,
    price = price,
    oldPrice = oldPrice,
    discountPercent = discountPercent,
    tag = tag,
    isFavorite = isFavorite,
)
