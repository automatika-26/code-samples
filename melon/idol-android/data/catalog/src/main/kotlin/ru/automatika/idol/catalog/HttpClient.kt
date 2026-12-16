package ru.automatika.idol.catalog

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URI

/**
 * Транспорт каталога. Модуль владеет этим интерфейсом и не знает,
 * кто его реализует: настоящая сеть, демо-ресурсы или тестовая заглушка.
 */
fun interface HttpClient {
    suspend fun get(url: String): ByteArray
}

sealed class HttpError(message: String) : IOException(message) {
    class NotFound(val url: String) : HttpError("Not found: $url")

    class Status(val code: Int, val url: String) : HttpError("HTTP $code: $url")
}

/** Реальная сеть на `HttpURLConnection`: без сторонних библиотек. */
class UrlConnectionHttpClient(
    private val timeoutMillis: Int = 15_000,
) : HttpClient {
    override suspend fun get(url: String): ByteArray = withContext(Dispatchers.IO) {
        val connection = URI(url).toURL().openConnection() as HttpURLConnection
        try {
            connection.connectTimeout = timeoutMillis
            connection.readTimeout = timeoutMillis
            when (val code = connection.responseCode) {
                in 200..299 -> connection.inputStream.use { it.readBytes() }
                404 -> throw HttpError.NotFound(url)
                else -> throw HttpError.Status(code, url)
            }
        } finally {
            connection.disconnect()
        }
    }
}

/**
 * Демо-бэкенд: отдаёт JSON и фотографии из ресурсов модуля.
 *
 * Адреса вида `bundle://catalog/v1/home` и `bundle://media/argent-01.jpg`
 * отображаются на `fixtures/v1/home.json` и `media/argent-01.jpg`.
 * Те же адреса и файлы, что и в iOS-версии.
 */
class BundledHttpClient : HttpClient {
    override suspend fun get(url: String): ByteArray = withContext(Dispatchers.IO) {
        val path = resourcePath(url) ?: throw HttpError.NotFound(url)
        val stream = BundledHttpClient::class.java.getResourceAsStream(path) ?: throw HttpError.NotFound(url)
        stream.use { it.readBytes() }
    }

    companion object {
        const val CATALOG_BASE_URL = "bundle://catalog"

        private const val ROOT = "/ru/automatika/idol/catalog"

        internal fun resourcePath(url: String): String? {
            val match = Regex("^bundle://([a-z]+)(/[^?#]*)$").matchEntire(url) ?: return null
            val (host, path) = match.destructured
            if (".." in path) return null
            return when (host) {
                "catalog" -> "$ROOT/fixtures$path.json"
                "media" -> "$ROOT/media$path"
                else -> null
            }
        }
    }
}
