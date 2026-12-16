package ru.automatika.idol.feature.home.domain

/**
 * Лента главной — упорядоченный список секций. Порядок и состав задаёт
 * бэкенд, экран лишь рисует каждую секцию: новая секция — новый класс,
 * существующие не меняются.
 */
data class HomeFeed(val sections: List<HomeSection>) {
    val audiences: List<Audience>
        get() = sections.firstNotNullOfOrNull { it as? HomeSection.Audiences }?.items.orEmpty()
}

sealed interface HomeSection {
    data class Hero(val banner: HeroBanner) : HomeSection
    data class Audiences(val items: List<Audience>) : HomeSection
    data class Categories(val items: List<HomeCategory>) : HomeSection
    data class ProductRail(val rail: ProductRailSection) : HomeSection
    data class Shoot(val lookbook: Lookbook) : HomeSection
    data class Tiles(val items: List<PromoTile>) : HomeSection
    data class Banner(val banner: PromoBanner) : HomeSection
    data class GiftCard(val promo: GiftCardPromo) : HomeSection
    data class Subscribe(val offer: SubscribeOffer) : HomeSection
}

/** Куда ведёт нажатие. Главная не знает, как устроены другие экраны. */
sealed interface HomeLink {
    data class Product(val id: String) : HomeLink
    data class Collection(val id: String, val title: String) : HomeLink
    data object Search : HomeLink
    data object Notifications : HomeLink
}

data class HomeProduct(
    val id: String,
    val name: String,
    val imageUrl: String?,
    val price: Int,
    val oldPrice: Int?,
    val discountPercent: Int?,
    val tag: String?,
)

data class HeroBanner(
    val imageUrl: String?,
    val title: String,
    val subtitle: String,
    val actionTitle: String,
    val link: HomeLink,
    val position: Int,
    val total: Int,
)

data class Audience(val id: String, val title: String)

data class HomeCategory(
    val id: String,
    val title: String,
    val imageUrl: String?,
    val isSale: Boolean,
    val link: HomeLink,
)

data class ProductRailSection(
    val id: String,
    val title: String?,
    val subtitle: String?,
    val products: List<HomeProduct>,
    /** Ссылка «ВСЕ» в заголовке; у ленты без заголовка её нет. */
    val allLink: HomeLink?,
)

data class Lookbook(
    val overline: String,
    val title: String,
    val subtitle: String,
    val imageUrl: String?,
    val featured: HomeProduct,
    val shootTitle: String,
    val products: List<HomeProduct>,
)

data class PromoTile(
    val id: String,
    val title: String,
    val subtitle: String,
    val imageUrl: String?,
    val link: HomeLink,
)

data class PromoBanner(
    val id: String,
    val overline: String,
    val title: String,
    val actionTitle: String,
    val imageUrl: String?,
    val link: HomeLink,
)

data class GiftCardPromo(
    val overline: String,
    val title: String,
    val actionTitle: String,
    val imageUrl: String?,
    val link: HomeLink,
)

data class SubscribeOffer(
    val headline: String,
    val text: String,
    val actionTitle: String,
    val link: HomeLink,
)
