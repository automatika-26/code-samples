package ru.automatika.idol.decorators

import kotlinx.coroutines.delay
import ru.automatika.idol.catalog.HttpClient
import kotlin.time.Duration

/**
 * Декоратор: добавляет сетевую задержку к любому клиенту. В демо делает
 * заметными состояния загрузки, не трогая ни клиент, ни экраны.
 */
class DelayingHttpClient(
    private val decoratee: HttpClient,
    private val delay: Duration,
) : HttpClient {
    override suspend fun get(url: String): ByteArray {
        delay(delay)
        return decoratee.get(url)
    }
}
