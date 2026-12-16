package ru.automatika.idol

import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import ru.automatika.idol.adapters.CartAdapter
import ru.automatika.idol.adapters.HomeFeedLoaderAdapter
import ru.automatika.idol.adapters.HttpImageLoader
import ru.automatika.idol.adapters.ProductLoaderAdapter
import ru.automatika.idol.arch.Reducer
import ru.automatika.idol.arch.logged
import ru.automatika.idol.cart.CartStoring
import ru.automatika.idol.cart.InMemoryCart
import ru.automatika.idol.catalog.BundledHttpClient
import ru.automatika.idol.catalog.CatalogService
import ru.automatika.idol.decorators.CachingImageLoader
import ru.automatika.idol.decorators.DelayingHttpClient
import ru.automatika.idol.decorators.LoggingHttpClient
import ru.automatika.idol.designsystem.IdolTheme
import ru.automatika.idol.designsystem.ImageLoading
import ru.automatika.idol.designsystem.LocalImageLoader
import ru.automatika.idol.feature.home.HomeModule
import ru.automatika.idol.feature.home.HomeStore
import ru.automatika.idol.feature.product.ProductModule
import ru.automatika.idol.feature.product.ProductStore
import ru.automatika.idol.navigation.AppRoot
import ru.automatika.idol.navigation.AppRouter
import ru.automatika.idol.navigation.CartBadge
import kotlin.time.Duration
import kotlin.time.Duration.Companion.milliseconds

/** Настройки сборки приложения. */
data class AppEnvironment(
    /** Задержка демо-бэкенда, чтобы были видны состояния загрузки. */
    val networkDelay: Duration,
    /** Писать в лог события и эффекты экранов. */
    val logsStateChanges: Boolean,
) {
    companion object {
        val Demo = AppEnvironment(networkDelay = 450.milliseconds, logsStateChanges = true)
    }
}

/**
 * Composition root — единственное место, где создаются конкретные типы
 * и модули соединяются адаптерами. Фичи получают только свои порты.
 */
class AppComposition(
    private val environment: AppEnvironment = AppEnvironment.Demo,
    private val log: AppLog = AndroidLog("IDOL"),
) {
    /** Время жизни фоновой работы приложения: общий кэш картинок. */
    private val appScope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    val router = AppRouter()
    private val badge = CartBadge()

    private val bundled = BundledHttpClient()
    private val catalog = CatalogService(
        client = LoggingHttpClient(DelayingHttpClient(bundled, environment.networkDelay), AndroidLog("IDOL.network")),
        baseUrl = BundledHttpClient.CATALOG_BASE_URL,
    )
    private val imageLoader: ImageLoading = CachingImageLoader(HttpImageLoader(bundled), appScope)
    private val cart: CartStoring = InMemoryCart()

    @Composable
    fun Root() {
        CompositionLocalProvider(LocalImageLoader provides imageLoader) {
            IdolTheme {
                AppRoot(
                    router = router,
                    badge = badge,
                    makeHomeStore = ::makeHomeStore,
                    makeProductStore = ::makeProductStore,
                )
            }
        }
    }

    /** Открывает диплинк `idol://…`. Возвращает `false`, если ссылка не распознана. */
    fun open(url: String): Boolean = router.handle(url)

    fun makeHomeStore(scope: CoroutineScope): HomeStore = HomeModule.makeStore(
        loader = HomeFeedLoaderAdapter(catalog),
        router = router,
        scope = scope,
        decorate = { it.loggedIfNeeded("Home") },
    )

    fun makeProductStore(id: String, scope: CoroutineScope): ProductStore = ProductModule.makeStore(
        productId = id,
        loader = ProductLoaderAdapter(catalog),
        cart = CartAdapter(cart, onCountChange = { badge.count = it }),
        router = router,
        scope = scope,
        decorate = { it.loggedIfNeeded("Product $id") },
    )

    private fun <S, E, F> Reducer<S, E, F>.loggedIfNeeded(name: String): Reducer<S, E, F> =
        if (environment.logsStateChanges) logged(name, log::debug) else this
}
