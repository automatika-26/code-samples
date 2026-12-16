package ru.automatika.idol.feature.product.ui

import android.content.Intent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowLeft
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.IosShare
import androidx.compose.material.icons.outlined.WarningAmber
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import kotlinx.coroutines.launch
import kotlin.math.roundToInt
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.ErrorStateView
import ru.automatika.idol.designsystem.components.GlassIconButton
import ru.automatika.idol.designsystem.components.LoadingStateView
import ru.automatika.idol.designsystem.components.ProductCardModel
import ru.automatika.idol.designsystem.components.Toast
import ru.automatika.idol.feature.product.ProductStore
import ru.automatika.idol.feature.product.domain.ProductDetails
import ru.automatika.idol.feature.product.domain.ProductSummary
import ru.automatika.idol.feature.product.presentation.ProductEvent
import ru.automatika.idol.feature.product.presentation.ProductState

/** Экран товара: галерея, выбор размера, описание, весь образ и рекомендации. */
@Composable
fun ProductScreen(store: ProductStore) {
    val state by store.state.collectAsStateWithLifecycle()
    LaunchedEffect(store) { store.send(ProductEvent.OnAppear) }
    val send: (ProductEvent) -> Unit = { store.send(it) }

    when (val phase = state.phase) {
        ProductState.Phase.Loading -> Box {
            LoadingStateView()
            BackButton(send)
        }
        is ProductState.Phase.Failed -> Box {
            ErrorStateView(title = "Товар недоступен", message = phase.message, onRetry = { send(ProductEvent.RetryTapped) })
            BackButton(send)
        }
        is ProductState.Phase.Loaded -> ProductContent(phase.product, state, send)
    }
}

@Composable
private fun BackButton(send: (ProductEvent) -> Unit) {
    GlassIconButton(
        icon = Icons.AutoMirrored.Filled.KeyboardArrowLeft,
        label = "Назад",
        onClick = { send(ProductEvent.CloseTapped) },
        modifier = Modifier.statusBarsPadding().padding(horizontal = 16.dp, vertical = 8.dp),
    )
}

private val GalleryHeight = 520.dp

/** Высота шапки над «Весь образ» при прокрутке к нему: секция не уходит под кнопки. */
private val LookScrollMargin = 72.dp

@Composable
internal fun ProductContent(product: ProductDetails, state: ProductState, send: (ProductEvent) -> Unit) {
    val scrollState = rememberScrollState()
    val scope = rememberCoroutineScope()
    val density = LocalDensity.current
    val compactThreshold = with(density) { (GalleryHeight - 140.dp).roundToPx() }
    val isHeaderCompact by remember { derivedStateOf { scrollState.value > compactThreshold } }
    var lookOffset by remember { mutableIntStateOf(0) }

    Column(Modifier.fillMaxSize().background(IdolColors.Paper)) {
        Box(Modifier.weight(1f)) {
            Column(Modifier.fillMaxSize().verticalScroll(scrollState)) {
                ProductGallery(
                    product = product,
                    index = state.galleryIndex,
                    height = GalleryHeight,
                    onIndexChange = { send(ProductEvent.GalleryPageChanged(it)) },
                    onWholeLook = product.wholeLook?.let {
                        {
                            val margin = with(density) { LookScrollMargin.roundToPx() }
                            scope.launch { scrollState.animateScrollTo(lookOffset - margin) }
                        }
                    },
                )
                ProductThumbnails(product.gallery, state.galleryIndex) { send(ProductEvent.GalleryPageChanged(it)) }
                ProductInfoSection(product)
                SizeSelectorSection(product, state.selectedSize, send)
                DeliverySection(product.delivery)
                AboutSection(product)
                MeasurementsSection(product.measurements)
                CareSection(product.composition, product.care)
                InfoAccordions(product.infoSections, state.expandedSections) { send(ProductEvent.SectionToggled(it)) }
                product.wholeLook?.let { look ->
                    WholeLookSection(
                        look = look,
                        currentId = product.id,
                        onAddAll = { send(ProductEvent.AddLookToCartTapped) },
                        modifier = Modifier.onGloballyPositioned { lookOffset = it.positionInParent().y.roundToInt() },
                    )
                }
                Recommendations("Сочетается с", product.pairsWith, state, send)
                Recommendations("Похожие", product.similar, state, send)
            }
            TopBar(product, state, isHeaderCompact, send)
            CartToast(state.cartStatus, Modifier.align(Alignment.BottomCenter).padding(bottom = 24.dp))
        }
        PurchaseBar(product, state, send)
    }

    if (state.isSizeSheetPresented) {
        SizeSheet(product, state, send)
    }
}

@Composable
private fun Recommendations(title: String, items: List<ProductSummary>, state: ProductState, send: (ProductEvent) -> Unit) {
    if (items.isEmpty()) return
    RecommendationsSection(
        title = title,
        items = items.map { it.cardModel(isFavorite = it.id in state.favoriteRecommendations) },
        onTap = { send(ProductEvent.RecommendationTapped(it)) },
        onFavorite = { send(ProductEvent.RecommendationFavoriteToggled(it)) },
    )
}

/**
 * Над галереей — круглые кнопки; когда галерея уехала, появляется
 * компактная тёмная шапка с названием: белый статус-бар остаётся читаемым.
 */
@Composable
private fun TopBar(product: ProductDetails, state: ProductState, isCompact: Boolean, send: (ProductEvent) -> Unit) {
    val context = LocalContext.current
    Box(Modifier.fillMaxWidth()) {
        AnimatedVisibility(
            visible = isCompact,
            enter = fadeIn(),
            exit = fadeOut(),
            modifier = Modifier.matchParentSize(),
        ) {
            Box(Modifier.fillMaxSize().background(IdolColors.Ink))
        }
        Row(
            modifier = Modifier
                .statusBarsPadding()
                .fillMaxWidth()
                .padding(start = 16.dp, end = 16.dp, top = 4.dp, bottom = 8.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            GlassIconButton(Icons.AutoMirrored.Filled.KeyboardArrowLeft, "Назад", { send(ProductEvent.CloseTapped) })
            CompactTitle(product.name, isCompact, Modifier.weight(1f))
            product.shareUrl?.let { url ->
                GlassIconButton(Icons.Outlined.IosShare, "Поделиться", {
                    val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, url)
                    context.startActivity(Intent.createChooser(send, null))
                })
            }
            GlassIconButton(
                icon = if (state.isFavorite) Icons.Filled.Favorite else Icons.Outlined.FavoriteBorder,
                label = if (state.isFavorite) "Убрать из избранного" else "В избранное",
                tint = if (state.isFavorite) IdolColors.Sale else IdolColors.Ink,
                onClick = { send(ProductEvent.FavoriteToggled) },
            )
        }
    }
}

@Composable
private fun CompactTitle(title: String, isVisible: Boolean, modifier: Modifier) {
    Box(modifier, contentAlignment = Alignment.Center) {
        AnimatedVisibility(isVisible, enter = fadeIn(), exit = fadeOut()) {
            IdolText(title, TextRole.CardName, color = IdolColors.Paper, maxLines = 1)
        }
    }
}

@Composable
private fun CartToast(status: ProductState.CartStatus, modifier: Modifier) {
    val message = when (status) {
        ProductState.CartStatus.Added -> "Добавлено в корзину"
        is ProductState.CartStatus.Failed -> status.message
        else -> null
    }
    AnimatedVisibility(
        visible = message != null,
        enter = slideInVertically { it } + fadeIn(),
        exit = slideOutVertically { it } + fadeOut(),
        modifier = modifier,
    ) {
        // Сообщение запоминается, чтобы текст не пропадал во время анимации исчезновения.
        val text = remember(message) { message } ?: return@AnimatedVisibility
        if (status is ProductState.CartStatus.Failed) Toast(text, icon = Icons.Outlined.WarningAmber) else Toast(text)
    }
}

internal fun ProductSummary.cardModel(isFavorite: Boolean) = ProductCardModel(
    id = id,
    imageUrl = imageUrl,
    name = name,
    price = price,
    oldPrice = oldPrice,
    discountPercent = discountPercent,
    tag = tag,
    isFavorite = isFavorite,
)

