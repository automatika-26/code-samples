package ru.automatika.idol.arch

/**
 * Чистая функция перехода: получает событие и текущее состояние, возвращает
 * новое состояние и, если нужна работа с внешним миром, описание эффекта.
 *
 * Reducer не выполняет побочных действий сам — поэтому вся логика экрана
 * проверяется синхронными тестами без моков и ожиданий.
 */
fun interface Reducer<State, Event, Effect> {
    fun reduce(state: State, event: Event): Next<State, Effect>
}

/** Результат шага: новое состояние и необязательный эффект. */
data class Next<out State, out Effect>(val state: State, val effect: Effect? = null)

/** `state.next()` — новое состояние без эффекта, `state.next(effect)` — с эффектом. */
fun <State, Effect> State.next(effect: Effect? = null): Next<State, Effect> = Next(this, effect)
