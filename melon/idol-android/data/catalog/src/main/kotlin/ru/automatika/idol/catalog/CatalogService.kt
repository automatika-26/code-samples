package ru.automatika.idol.catalog

import kotlinx.serialization.DeserializationStrategy
import kotlinx.serialization.json.Json

/** Эндпоинты каталога поверх любого [HttpClient]. */
class CatalogService(
    private val client: HttpClient,
    private val baseUrl: String,
) {
    suspend fun homeFeed(): HomeFeedDto = get("v1/home", HomeFeedDto.serializer())

    suspend fun product(id: String): ProductDto = get("v1/products/$id", ProductDto.serializer())

    private suspend fun <T> get(path: String, deserializer: DeserializationStrategy<T>): T {
        val bytes = client.get("${baseUrl.trimEnd('/')}/$path")
        return json.decodeFromString(deserializer, bytes.decodeToString())
    }

    companion object {
        /** Новые поля в ответе не ломают старое приложение. */
        internal val json = Json { ignoreUnknownKeys = true }
    }
}
