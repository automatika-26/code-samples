package ru.automatika.idol.feature.home

import ru.automatika.idol.arch.next
import ru.automatika.idol.feature.home.domain.Audience
import ru.automatika.idol.feature.home.domain.HomeFeed
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.HomeSection
import ru.automatika.idol.feature.home.presentation.HomeEffect
import ru.automatika.idol.feature.home.presentation.HomeEvent
import ru.automatika.idol.feature.home.presentation.HomeReducer
import ru.automatika.idol.feature.home.presentation.HomeState
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class HomeReducerTest {
    private val sut = HomeReducer
    private val feed = HomeFeed(listOf(HomeSection.Audiences(listOf(Audience("women", "Женщинам"), Audience("men", "Мужчинам")))))
    private val loaded = HomeState(phase = HomeState.Phase.Loaded(feed))

    @Test
    fun onAppear_whileLoading_requestsFeed() {
        assertEquals(HomeState().next(HomeEffect.LoadFeed), sut.reduce(HomeState(), HomeEvent.OnAppear))
    }

    @Test
    fun onAppear_whenLoaded_doesNotReload() {
        assertNull(sut.reduce(loaded, HomeEvent.OnAppear).effect)
    }

    @Test
    fun feedLoaded_showsFeed_andSelectsFirstAudience() {
        val state = sut.reduce(HomeState(), HomeEvent.FeedLoaded(feed)).state

        assertEquals(HomeState.Phase.Loaded(feed), state.phase)
        assertEquals("women", state.selectedAudienceId)
    }

    @Test
    fun feedLoaded_keepsAudienceChosenByUser() {
        val state = sut.reduce(loaded.copy(selectedAudienceId = "men"), HomeEvent.FeedLoaded(feed)).state

        assertEquals("men", state.selectedAudienceId)
    }

    @Test
    fun feedFailed_onFirstLoad_showsError() {
        val state = sut.reduce(HomeState(), HomeEvent.FeedFailed("Ошибка")).state

        assertEquals(HomeState.Phase.Failed("Ошибка"), state.phase)
    }

    @Test
    fun feedFailed_duringRefresh_keepsShownFeed() {
        val state = sut.reduce(loaded.copy(isRefreshing = true), HomeEvent.FeedFailed("Ошибка")).state

        assertEquals(HomeState.Phase.Loaded(feed), state.phase)
        assertEquals(false, state.isRefreshing)
    }

    @Test
    fun refreshPulled_twice_requestsFeedOnce() {
        val first = sut.reduce(loaded, HomeEvent.RefreshPulled)
        val second = sut.reduce(first.state, HomeEvent.RefreshPulled)

        assertEquals(HomeEffect.LoadFeed, first.effect)
        assertNull(second.effect)
    }

    @Test
    fun retryTapped_returnsToLoading() {
        val next = sut.reduce(HomeState(phase = HomeState.Phase.Failed("Ошибка")), HomeEvent.RetryTapped)

        assertEquals(HomeState.Phase.Loading, next.state.phase)
        assertEquals(HomeEffect.LoadFeed, next.effect)
    }

    @Test
    fun favoriteToggled_addsThenRemoves() {
        val added = sut.reduce(loaded, HomeEvent.FavoriteToggled("ID1")).state
        val removed = sut.reduce(added, HomeEvent.FavoriteToggled("ID1")).state

        assertEquals(setOf("ID1"), added.favorites)
        assertEquals(emptySet(), removed.favorites)
    }

    @Test
    fun linkTapped_opensLink() {
        val link = HomeLink.Product("ID1")

        assertEquals(HomeEffect.Open(link), sut.reduce(loaded, HomeEvent.LinkTapped(link)).effect)
    }
}
