package ru.automatika.idol.decorators

import androidx.compose.ui.graphics.ImageBitmap
import kotlinx.coroutines.CoroutineScope
import ru.automatika.idol.designsystem.ImageLoading

/** Декоратор кэша для любого [ImageLoading]: картинка грузится один раз, пока помещается в кэш. */
class CachingImageLoader(
    private val decoratee: ImageLoading,
    scope: CoroutineScope,
    maxEntries: Int = 120,
) : ImageLoading {
    private val cache = InFlightCache<String, ImageBitmap>(scope, maxEntries)

    override suspend fun image(url: String): ImageBitmap = cache.get(url) { decoratee.image(url) }
}
