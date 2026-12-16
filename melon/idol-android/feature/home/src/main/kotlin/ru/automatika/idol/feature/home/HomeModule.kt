package ru.automatika.idol.feature.home

import kotlinx.coroutines.CoroutineScope
import ru.automatika.idol.arch.Reducer
import ru.automatika.idol.arch.Store
import ru.automatika.idol.feature.home.domain.HomeFeedLoading
import ru.automatika.idol.feature.home.domain.HomeRouting
import ru.automatika.idol.feature.home.presentation.HomeEffect
import ru.automatika.idol.feature.home.presentation.HomeEffectHandler
import ru.automatika.idol.feature.home.presentation.HomeEvent
import ru.automatika.idol.feature.home.presentation.HomeReducer
import ru.automatika.idol.feature.home.presentation.HomeState

typealias HomeStore = Store<HomeState, HomeEvent>

/** Точка сборки фичи: принимает порты, возвращает готовое хранилище экрана. */
object HomeModule {
    fun makeStore(
        loader: HomeFeedLoading,
        router: HomeRouting,
        scope: CoroutineScope,
        decorate: (Reducer<HomeState, HomeEvent, HomeEffect>) -> Reducer<HomeState, HomeEvent, HomeEffect> = { it },
    ): HomeStore = Store(
        initial = HomeState(),
        reducer = decorate(HomeReducer),
        effectHandler = HomeEffectHandler(loader, router),
        scope = scope,
    )
}
