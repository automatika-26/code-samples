package ru.automatika.idol.arch

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/**
 * Хранилище состояния экрана.
 *
 * Экран видит только `State` и `Event`: конкретные [Reducer] и [EffectHandler]
 * скрыты внутри, поэтому UI не зависит от реализации, а в превью и тестах
 * получает хранилище с заглушками. Время жизни эффектов задаёт `scope`:
 * в приложении это `viewModelScope`, в тестах — `TestScope`.
 *
 * Хранилище рассчитано на один поток — главный: так же, как и Compose.
 */
class Store<State, Event> private constructor(
    initial: State,
    private val scope: CoroutineScope,
    private val process: (State, Event) -> Pair<State, Flow<Event>?>,
) {
    private val mutableState = MutableStateFlow(initial)

    val state: StateFlow<State> = mutableState.asStateFlow()

    /**
     * Передаёт событие в Reducer и запускает эффект, если он нужен.
     * Возвращает задачу эффекта: «потянуть, чтобы обновить» и тесты ждут её через `join()`.
     */
    fun send(event: Event): Job? {
        val (newState, events) = process(mutableState.value, event)
        mutableState.value = newState
        if (events == null) return null
        return scope.launch {
            events.collect { next -> send(next)?.join() }
        }
    }

    companion object {
        operator fun <State, Event, Effect> invoke(
            initial: State,
            reducer: Reducer<State, Event, Effect>,
            effectHandler: EffectHandler<Effect, Event>,
            scope: CoroutineScope,
        ): Store<State, Event> = Store(initial, scope) { state, event ->
            val next = reducer.reduce(state, event)
            // Flow холодный: работа начнётся только в send, внутри scope.
            next.state to next.effect?.let(effectHandler::handle)
        }
    }
}
