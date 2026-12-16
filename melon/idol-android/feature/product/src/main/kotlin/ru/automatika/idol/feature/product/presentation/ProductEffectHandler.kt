package ru.automatika.idol.feature.product.presentation

import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import ru.automatika.idol.arch.EffectHandler
import ru.automatika.idol.arch.catchingFailures
import ru.automatika.idol.arch.fireAndForget
import ru.automatika.idol.arch.single
import ru.automatika.idol.feature.product.domain.CartAdding
import ru.automatika.idol.feature.product.domain.ProductLoading
import ru.automatika.idol.feature.product.domain.ProductRouting
import kotlin.time.Duration
import kotlin.time.Duration.Companion.seconds

class ProductEffectHandler(
    private val loader: ProductLoading,
    private val cart: CartAdding,
    private val router: ProductRouting,
    private val toastDuration: Duration = 2.seconds,
) : EffectHandler<ProductEffect, ProductEvent> {
    override fun handle(effect: ProductEffect): Flow<ProductEvent> = when (effect) {
        is ProductEffect.Load -> single {
            catchingFailures { loader.loadProduct(effect.id) }.fold(
                onSuccess = { ProductEvent.ProductLoaded(it) },
                onFailure = { ProductEvent.ProductFailed(LOAD_ERROR) },
            )
        }

        is ProductEffect.AddToCart -> single {
            catchingFailures { cart.add(effect.items) }.fold(
                onSuccess = { ProductEvent.AddedToCart },
                onFailure = { ProductEvent.AddToCartFailed(CART_ERROR) },
            )
        }

        ProductEffect.DismissToastLater -> single {
            delay(toastDuration)
            ProductEvent.ToastDismissed
        }

        ProductEffect.Close -> fireAndForget { router.close() }

        is ProductEffect.OpenProduct -> fireAndForget { router.openProduct(effect.id) }
    }

    companion object {
        const val LOAD_ERROR = "Карточка товара сейчас недоступна. Попробуйте открыть её позже."
        const val CART_ERROR = "Не получилось добавить в корзину"
    }
}
