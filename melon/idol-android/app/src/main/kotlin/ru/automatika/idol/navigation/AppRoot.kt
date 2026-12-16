package ru.automatika.idol.navigation

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.navigation3.rememberViewModelStoreNavEntryDecorator
import androidx.navigation3.runtime.entryProvider
import androidx.navigation3.runtime.rememberSaveableStateHolderNavEntryDecorator
import androidx.navigation3.ui.NavDisplay
import kotlinx.coroutines.CoroutineScope
import ru.automatika.idol.feature.home.HomeStore
import ru.automatika.idol.feature.home.ui.HomeScreen
import ru.automatika.idol.feature.product.ProductStore
import ru.automatika.idol.feature.product.ui.ProductScreen

private val TabBarBottomGap = 4.dp

/**
 * Корневой экран: вкладки, стек главной и плавающий таб-бар.
 * Хранилища создаёт composition root; здесь они только привязываются к жизни экрана.
 */
@Composable
fun AppRoot(
    router: AppRouter,
    badge: CartBadge,
    makeHomeStore: (CoroutineScope) -> HomeStore,
    makeProductStore: (String, CoroutineScope) -> ProductStore,
) {
    val navigationBar = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    val tabBarSpace = PaddingValues(bottom = TabBarHeight + TabBarBottomGap + navigationBar + 12.dp)

    Box(Modifier.fillMaxSize()) {
        when (router.selectedTab) {
            AppTab.Home -> NavDisplay(
                backStack = router.backStack,
                onBack = router::close,
                entryDecorators = listOf(
                    rememberSaveableStateHolderNavEntryDecorator(),
                    rememberViewModelStoreNavEntryDecorator(),
                ),
                entryProvider = entryProvider {
                    entry<AppRoute.Home> {
                        HomeScreen(rememberStore(makeHomeStore), contentPadding = tabBarSpace)
                    }
                    entry<AppRoute.Product> { route ->
                        ProductScreen(rememberStore { scope -> makeProductStore(route.id, scope) })
                    }
                    entry<AppRoute.Section> { route ->
                        SectionPlaceholder(route.title, onBack = router::close)
                    }
                },
            )
            else -> SectionPlaceholder(router.selectedTab.title)
        }

        if (router.isAtRoot || router.selectedTab != AppTab.Home) {
            FloatingTabBar(
                selected = router.selectedTab,
                cartCount = badge.count,
                onSelect = { router.selectedTab = it },
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .navigationBarsPadding()
                    .padding(bottom = TabBarBottomGap),
            )
        }
    }
}
