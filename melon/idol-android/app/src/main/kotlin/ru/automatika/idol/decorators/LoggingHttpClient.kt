package ru.automatika.idol.decorators

import kotlinx.coroutines.CancellationException
import ru.automatika.idol.AppLog
import ru.automatika.idol.catalog.HttpClient
import kotlin.time.measureTimedValue

/** Декоратор: пишет в лог каждый запрос, его размер, длительность и ошибку. */
class LoggingHttpClient(
    private val decoratee: HttpClient,
    private val log: AppLog,
) : HttpClient {
    override suspend fun get(url: String): ByteArray {
        try {
            val (bytes, duration) = measureTimedValue { decoratee.get(url) }
            log.debug("GET $url — ${bytes.size} B, $duration")
            return bytes
        } catch (cancellation: CancellationException) {
            throw cancellation
        } catch (error: Exception) {
            log.error("GET $url — ${error.message}")
            throw error
        }
    }
}
