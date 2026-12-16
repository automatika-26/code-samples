package ru.automatika.idol.feature.home.presentation

import kotlinx.coroutines.flow.Flow
import ru.automatika.idol.arch.EffectHandler
import ru.automatika.idol.arch.catchingFailures
import ru.automatika.idol.arch.fireAndForget
import ru.automatika.idol.arch.single
import ru.automatika.idol.feature.home.domain.HomeFeedLoading
import ru.automatika.idol.feature.home.domain.HomeRouting

class HomeEffectHandler(
    private val loader: HomeFeedLoading,
    private val router: HomeRouting,
) : EffectHandler<HomeEffect, HomeEvent> {
    override fun handle(effect: HomeEffect): Flow<HomeEvent> = when (effect) {
        HomeEffect.LoadFeed -> single {
            catchingFailures { loader.loadFeed() }.fold(
                onSuccess = { HomeEvent.FeedLoaded(it) },
                onFailure = { HomeEvent.FeedFailed(LOAD_ERROR) },
            )
        }

        is HomeEffect.Open -> fireAndForget { router.open(effect.link) }
    }

    companion object {
        const val LOAD_ERROR = "Не удалось загрузить витрину. Проверьте соединение и попробуйте ещё раз."
    }
}
