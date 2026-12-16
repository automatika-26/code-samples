package ru.automatika.idol.adapters

import android.graphics.BitmapFactory
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import ru.automatika.idol.catalog.HttpClient
import ru.automatika.idol.designsystem.ImageLoading

/**
 * Адаптер: транспорт каталога [HttpClient] → интерфейс дизайн-системы [ImageLoading].
 * Декодирует картинку вне главного потока и готовит её к отрисовке.
 */
class HttpImageLoader(private val client: HttpClient) : ImageLoading {
    class UndecodableImage(url: String) : IllegalStateException("Cannot decode image: $url")

    override suspend fun image(url: String): ImageBitmap {
        val bytes = client.get(url)
        return withContext(Dispatchers.Default) {
            val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size) ?: throw UndecodableImage(url)
            bitmap.prepareToDraw()
            bitmap.asImageBitmap()
        }
    }
}
