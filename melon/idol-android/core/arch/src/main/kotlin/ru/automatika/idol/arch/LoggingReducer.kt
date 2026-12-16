package ru.automatika.idol.arch

/**
 * Декоратор: пишет в лог каждое событие и запрошенный эффект,
 * не меняя поведение исходного [Reducer].
 */
class LoggingReducer<State, Event, Effect>(
    private val base: Reducer<State, Event, Effect>,
    private val name: String,
    private val log: (String) -> Unit,
) : Reducer<State, Event, Effect> {
    override fun reduce(state: State, event: Event): Next<State, Effect> {
        val next = base.reduce(state, event)
        log("[$name] $event → ${next.effect ?: "—"}")
        return next
    }
}

fun <State, Event, Effect> Reducer<State, Event, Effect>.logged(
    name: String,
    log: (String) -> Unit,
): Reducer<State, Event, Effect> = LoggingReducer(this, name, log)
