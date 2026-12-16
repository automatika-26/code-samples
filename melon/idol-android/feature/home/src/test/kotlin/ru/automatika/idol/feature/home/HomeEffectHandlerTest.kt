package ru.automatika.idol.feature.home

import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.test.runTest
import ru.automatika.idol.feature.home.domain.HomeFeed
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.HomeRouting
import ru.automatika.idol.feature.home.presentation.HomeEffect
import ru.automatika.idol.feature.home.presentation.HomeEffectHandler
import ru.automatika.idol.feature.home.presentation.HomeEvent
import java.io.IOException
import kotlin.test.Test
import kotlin.test.assertEquals

class HomeEffectHandlerTest {
    private val router = RouterSpy()

    @Test
    fun loadFeed_success_emitsFeedLoaded() = runTest {
        val feed = HomeFeed(emptyList())
        val sut = HomeEffectHandler(loader = { feed }, router = router)

        assertEquals(listOf<HomeEvent>(HomeEvent.FeedLoaded(feed)), sut.handle(HomeEffect.LoadFeed).toList())
    }

    @Test
    fun loadFeed_failure_emitsUserFacingMessage() = runTest {
        val sut = HomeEffectHandler(loader = { throw IOException("offline") }, router = router)

        assertEquals(
            listOf<HomeEvent>(HomeEvent.FeedFailed(HomeEffectHandler.LOAD_ERROR)),
            sut.handle(HomeEffect.LoadFeed).toList(),
        )
    }

    @Test
    fun open_passesLinkToRouter_withoutReply() = runTest {
        val sut = HomeEffectHandler(loader = { HomeFeed(emptyList()) }, router = router)

        val events = sut.handle(HomeEffect.Open(HomeLink.Search)).toList()

        assertEquals(emptyList(), events)
        assertEquals(listOf<HomeLink>(HomeLink.Search), router.opened)
    }

    private class RouterSpy : HomeRouting {
        val opened = mutableListOf<HomeLink>()

        override fun open(link: HomeLink) {
            opened += link
        }
    }
}
