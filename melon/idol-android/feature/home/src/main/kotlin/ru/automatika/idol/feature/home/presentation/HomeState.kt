package ru.automatika.idol.feature.home.presentation

import ru.automatika.idol.feature.home.domain.HomeFeed
import ru.automatika.idol.feature.home.domain.HomeLink

data class HomeState(
    val phase: Phase = Phase.Loading,
    val isRefreshing: Boolean = false,
    val selectedAudienceId: String? = null,
    val favorites: Set<String> = emptySet(),
) {
    sealed interface Phase {
        data object Loading : Phase
        data class Loaded(val feed: HomeFeed) : Phase
        data class Failed(val message: String) : Phase
    }
}

sealed interface HomeEvent {
    data object OnAppear : HomeEvent
    data object RetryTapped : HomeEvent
    data object RefreshPulled : HomeEvent
    data class FeedLoaded(val feed: HomeFeed) : HomeEvent
    data class FeedFailed(val message: String) : HomeEvent
    data class AudienceSelected(val id: String) : HomeEvent
    data class FavoriteToggled(val productId: String) : HomeEvent
    data class LinkTapped(val link: HomeLink) : HomeEvent
}

sealed interface HomeEffect {
    data object LoadFeed : HomeEffect
    data class Open(val link: HomeLink) : HomeEffect
}
