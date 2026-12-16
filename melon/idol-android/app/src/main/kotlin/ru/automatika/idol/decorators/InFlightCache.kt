package ru.automatika.idol.decorators

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.async
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/**
 * Кэш с ограничением по числу записей и склейкой одновременных запросов:
 * повторный запрос того же ключа не запускает загрузку заново, а ждёт уже идущую.
 *
 * Загрузка идёт в [scope] кэша, а не вызывающего: если экран, запросивший картинку,
 * закрылся, остальные ожидающие всё равно её получат.
 */
class InFlightCache<K : Any, V : Any>(
    private val scope: CoroutineScope,
    private val maxEntries: Int = 120,
) {
    private val mutex = Mutex()
    private val entries = object : LinkedHashMap<K, V>(16, 0.75f, true) {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<K, V>?): Boolean = size > maxEntries
    }
    private val inFlight = mutableMapOf<K, Deferred<V>>()

    suspend fun get(key: K, load: suspend () -> V): V {
        val task = mutex.withLock {
            entries[key]?.let { return it }
            inFlight.getOrPut(key) {
                scope.async {
                    try {
                        load().also { value -> mutex.withLock { entries[key] = value } }
                    } finally {
                        mutex.withLock { inFlight.remove(key) }
                    }
                }
            }
        }
        return task.await()
    }
}
