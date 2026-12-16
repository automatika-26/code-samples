package ru.automatika.idol.arch

import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class StoreTest {
    private sealed interface Event {
        data object Increment : Event
        data object Load : Event
        data class Loaded(val value: Int) : Event
        data object Ping : Event
    }

    private sealed interface Effect {
        data object Fetch : Effect
        data object Silent : Effect
    }

    private val reducer = Reducer<Int, Event, Effect> { state, event ->
        when (event) {
            Event.Increment -> (state + 1).next()
            Event.Load -> state.next(Effect.Fetch)
            is Event.Loaded -> event.value.next()
            Event.Ping -> state.next(Effect.Silent)
        }
    }

    private val handler = EffectHandler<Effect, Event> { effect ->
        when (effect) {
            Effect.Fetch -> flowOf(Event.Loaded(42))
            Effect.Silent -> fireAndForget {}
        }
    }

    @Test
    fun send_eventWithoutEffect_updatesStateSynchronously() = runTest {
        val sut = Store(0, reducer, handler, this)

        val job = sut.send(Event.Increment)

        assertNull(job)
        assertEquals(1, sut.state.value)
    }

    @Test
    fun send_eventWithEffect_feedsEffectResultBackIntoReducer() = runTest {
        val sut = Store(0, reducer, handler, this)

        sut.send(Event.Load)?.join()

        assertEquals(42, sut.state.value)
    }

    @Test
    fun send_effectWithoutReply_keepsState() = runTest {
        val sut = Store(7, reducer, handler, this)

        sut.send(Event.Ping)?.join()

        assertEquals(7, sut.state.value)
    }

    @Test
    fun loggingReducer_logsEventAndEffect_withoutChangingBehaviour() {
        val lines = mutableListOf<String>()
        val sut = reducer.logged("Counter") { lines += it }

        val next = sut.reduce(1, Event.Load)

        assertEquals(Next(1, Effect.Fetch), next)
        assertEquals(listOf("[Counter] Load → Fetch"), lines)
    }

    @Test
    fun catchingFailures_rethrowsCancellation() {
        val result = runCatching {
            catchingFailures { throw kotlinx.coroutines.CancellationException("closed") }
        }

        assert(result.exceptionOrNull() is kotlinx.coroutines.CancellationException)
    }
}
