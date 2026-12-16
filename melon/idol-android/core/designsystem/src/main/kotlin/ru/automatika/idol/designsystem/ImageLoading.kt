package ru.automatika.idol.designsystem

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.produceState
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import kotlinx.coroutines.CancellationException

/**
 * Загрузка изображений — интерфейс, которым владеет дизайн-система.
 * Откуда берутся байты — сеть, ресурсы или кэш — решает composition root.
 */
fun interface ImageLoading {
    suspend fun image(url: String): ImageBitmap
}

/** Значение по умолчанию: ничего не грузит, [RemoteImage] показывает плашку. */
object MissingImageLoader : ImageLoading {
    override suspend fun image(url: String): ImageBitmap = error("ImageLoading is not configured")
}

val LocalImageLoader = staticCompositionLocalOf<ImageLoading> { MissingImageLoader }

/**
 * Изображение по адресу. Пока картинка грузится или если её нет,
 * виден фон `Mist` — как пустая карточка в каталоге idol.ru.
 *
 * @param zoom увеличение для пэкшотов: на фото idol.ru у вещи большие поля.
 */
@Composable
fun RemoteImage(
    url: String?,
    modifier: Modifier = Modifier,
    contentScale: ContentScale = ContentScale.Crop,
    alignment: Alignment = Alignment.Center,
    zoom: Float = 1f,
) {
    val loader = LocalImageLoader.current
    val bitmap by produceState<ImageBitmap?>(initialValue = null, url, loader) {
        value = url?.let { loadOrNull(loader, it) }
    }
    val alpha by animateFloatAsState(if (bitmap == null) 0f else 1f, tween(200), label = "image-fade")

    Box(modifier.background(IdolColors.Mist).clipToBounds()) {
        bitmap?.let {
            Image(
                bitmap = it,
                contentDescription = null,
                contentScale = contentScale,
                alignment = alignment,
                modifier = Modifier
                    .fillMaxSize()
                    .graphicsLayer {
                        this.alpha = alpha
                        scaleX = zoom
                        scaleY = zoom
                    },
            )
        }
    }
}

/** Ошибка загрузки оставляет плашку; отмена (картинка ушла с экрана) пробрасывается дальше. */
private suspend fun loadOrNull(loader: ImageLoading, url: String): ImageBitmap? =
    try {
        loader.image(url)
    } catch (cancellation: CancellationException) {
        throw cancellation
    } catch (_: Exception) {
        null
    }
