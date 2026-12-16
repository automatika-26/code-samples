package ru.automatika.idol.feature.home.presentation

import ru.automatika.idol.arch.Next
import ru.automatika.idol.arch.Reducer
import ru.automatika.idol.arch.next

/** Вся логика главной — синхронная и чистая. */
object HomeReducer : Reducer<HomeState, HomeEvent, HomeEffect> {
    override fun reduce(state: HomeState, event: HomeEvent): Next<HomeState, HomeEffect> = when (event) {
        HomeEvent.OnAppear ->
            if (state.phase is HomeState.Phase.Loading) state.next(HomeEffect.LoadFeed) else state.next()

        HomeEvent.RetryTapped ->
            state.copy(phase = HomeState.Phase.Loading).next(HomeEffect.LoadFeed)

        HomeEvent.RefreshPulled ->
            if (state.isRefreshing) state.next() else state.copy(isRefreshing = true).next(HomeEffect.LoadFeed)

        is HomeEvent.FeedLoaded -> state.copy(
            phase = HomeState.Phase.Loaded(event.feed),
            isRefreshing = false,
            selectedAudienceId = state.selectedAudienceId ?: event.feed.audiences.firstOrNull()?.id,
        ).next()

        is HomeEvent.FeedFailed ->
            // Неудачное обновление не прячет уже показанную ленту.
            if (state.phase is HomeState.Phase.Loaded) {
                state.copy(isRefreshing = false).next()
            } else {
                state.copy(isRefreshing = false, phase = HomeState.Phase.Failed(event.message)).next()
            }

        is HomeEvent.AudienceSelected -> state.copy(selectedAudienceId = event.id).next()

        is HomeEvent.FavoriteToggled -> state.copy(favorites = state.favorites.toggled(event.productId)).next()

        is HomeEvent.LinkTapped -> state.next(HomeEffect.Open(event.link))
    }
}

internal fun <T> Set<T>.toggled(element: T): Set<T> = if (element in this) this - element else this + element
