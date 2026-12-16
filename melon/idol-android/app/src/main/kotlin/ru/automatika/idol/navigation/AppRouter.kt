package ru.automatika.idol.navigation

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.GridView
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.GridView
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Person
import androidx.compose.material.icons.outlined.ShoppingBag
import ru.automatika.idol.adapters.DeepLink
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.HomeRouting
import ru.automatika.idol.feature.product.domain.ProductRouting

/** Экраны стека главной. Корень стека — сама главная. */
sealed interface AppRoute {
    data object Home : AppRoute
    data class Product(val id: String) : AppRoute
    data class Section(val title: String) : AppRoute
}

enum class AppTab(val title: String, val icon: ImageVector, val selectedIcon: ImageVector) {
    Home("Главная", Icons.Outlined.Home, Icons.Filled.Home),
    Catalog("Каталог", Icons.Outlined.GridView, Icons.Filled.GridView),
    Favorites("Избранное", Icons.Outlined.FavoriteBorder, Icons.Filled.Favorite),
    Cart("Корзина", Icons.Outlined.ShoppingBag, Icons.Filled.ShoppingBag),
    Profile("Профиль", Icons.Outlined.Person, Icons.Filled.Person),
}

/**
 * Навигация приложения. Реализует порты маршрутизации обеих фич:
 * фичи просят «открой товар», а как это выглядит — решает только приложение.
 * Стек — обычный список в Compose-состоянии: Navigation 3 рисует его как есть.
 */
class AppRouter : HomeRouting, ProductRouting {
    var selectedTab by mutableStateOf(AppTab.Home)

    val backStack = mutableStateListOf<AppRoute>(AppRoute.Home)

    val isAtRoot: Boolean get() = backStack.size == 1

    // HomeRouting

    override fun open(link: HomeLink) {
        backStack += when (link) {
            is HomeLink.Product -> AppRoute.Product(link.id)
            is HomeLink.Collection -> AppRoute.Section(link.title)
            HomeLink.Search -> AppRoute.Section("Поиск")
            HomeLink.Notifications -> AppRoute.Section("Уведомления")
        }
    }

    // ProductRouting

    override fun close() {
        if (backStack.size > 1) backStack.removeAt(backStack.lastIndex)
    }

    override fun openProduct(id: String) {
        backStack += AppRoute.Product(id)
    }

    // Deep links

    /** Открывает ссылку извне: с сайта, из пуша или `adb shell am start -d idol://…`. */
    fun handle(url: String): Boolean {
        val route = when (val link = DeepLink.parse(url)) {
            is DeepLink.Product -> AppRoute.Product(link.id)
            is DeepLink.Collection -> AppRoute.Section(link.title)
            null -> return false
        }
        selectedTab = AppTab.Home
        backStack.retainAll { it == AppRoute.Home }
        backStack += route
        return true
    }
}

/** Число вещей в корзине для бейджа таб-бара. */
class CartBadge {
    var count by mutableIntStateOf(0)
}
