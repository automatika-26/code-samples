package ru.automatika.idol.arch

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.emptyFlow
import kotlinx.coroutines.flow.flow

/**
 * Исполняет эффекты, которые запросил [Reducer], и сообщает о результате
 * новыми событиями. Здесь живут сеть, хранилища и навигация — всё, что
 * приходит через зависимости, переданные в конструктор.
 */
fun interface EffectHandler<Effect, Event> {
    fun handle(effect: Effect): Flow<Event>
}

/** Поток из одной асинхронной операции; `null` — без ответного события. */
fun <Event : Any> single(operation: suspend () -> Event?): Flow<Event> = flow {
    operation()?.let { emit(it) }
}

/** Эффект без ответного события: например, навигация. */
fun <Event : Any> fireAndForget(operation: suspend () -> Unit): Flow<Event> = flow {
    operation()
}

/** Эффект, у которого нет работы. */
fun <Event : Any> noEvents(): Flow<Event> = emptyFlow()

/**
 * Как `runCatching`, но не перехватывает отмену корутины: закрытый экран
 * должен остановить загрузку, а не превратить отмену в сообщение об ошибке.
 */
inline fun <T> catchingFailures(block: () -> T): Result<T> =
    try {
        Result.success(block())
    } catch (cancellation: CancellationException) {
        throw cancellation
    } catch (error: Exception) {
        Result.failure(error)
    }
