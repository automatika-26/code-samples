package ru.automatika.idol.adapters

import ru.automatika.idol.catalog.CatalogService
import ru.automatika.idol.catalog.HomeFeedDto
import ru.automatika.idol.catalog.ProductCardDto
import ru.automatika.idol.catalog.SectionDto
import ru.automatika.idol.feature.home.domain.Audience
import ru.automatika.idol.feature.home.domain.GiftCardPromo
import ru.automatika.idol.feature.home.domain.HeroBanner
import ru.automatika.idol.feature.home.domain.HomeCategory
import ru.automatika.idol.feature.home.domain.HomeFeed
import ru.automatika.idol.feature.home.domain.HomeFeedLoading
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.HomeProduct
import ru.automatika.idol.feature.home.domain.HomeSection
import ru.automatika.idol.feature.home.domain.Lookbook
import ru.automatika.idol.feature.home.domain.ProductRailSection
import ru.automatika.idol.feature.home.domain.PromoBanner
import ru.automatika.idol.feature.home.domain.PromoTile
import ru.automatika.idol.feature.home.domain.SubscribeOffer

/** Адаптер: [CatalogService] (формат API) → порт главной [HomeFeedLoading] (модель экрана). */
class HomeFeedLoaderAdapter(private val service: CatalogService) : HomeFeedLoading {
    override suspend fun loadFeed(): HomeFeed = HomeFeedMapper.map(service.homeFeed())
}

object HomeFeedMapper {
    class InvalidLink(link: String) : IllegalArgumentException("Unsupported link: $link")

    /**
     * Секции с неизвестным типом или битыми данными пропускаются:
     * одна ошибка в выдаче не должна ломать всю главную.
     */
    fun map(dto: HomeFeedDto): HomeFeed = HomeFeed(dto.sections.mapNotNull { runCatching { section(it) }.getOrNull() })

    private fun section(dto: SectionDto): HomeSection? = when (dto) {
        is SectionDto.Hero -> HomeSection.Hero(
            HeroBanner(
                imageUrl = dto.image,
                title = dto.title,
                subtitle = dto.subtitle,
                actionTitle = dto.action,
                link = link(dto.link),
                position = dto.position,
                total = dto.total,
            ),
        )
        is SectionDto.Audiences -> HomeSection.Audiences(dto.items.map { Audience(it.id, it.title) })
        is SectionDto.Categories -> HomeSection.Categories(
            dto.items.map { HomeCategory(it.id, it.title, it.image, isSale = it.isSale ?: false, link = link(it.link)) },
        )
        is SectionDto.ProductRail -> HomeSection.ProductRail(
            ProductRailSection(
                id = dto.id,
                title = dto.title,
                subtitle = dto.subtitle,
                products = dto.products.map(::product),
                allLink = dto.link?.let(::link),
            ),
        )
        is SectionDto.Lookbook -> {
            val products = dto.products.map(::product)
            products.firstOrNull { it.id == dto.featuredProductId }?.let { featured ->
                HomeSection.Shoot(
                    Lookbook(
                        overline = dto.overline,
                        title = dto.title,
                        subtitle = dto.subtitle,
                        imageUrl = dto.image,
                        featured = featured,
                        shootTitle = dto.shootTitle,
                        products = products,
                    ),
                )
            }
        }
        is SectionDto.Tiles -> HomeSection.Tiles(
            dto.items.map { PromoTile(it.id, it.title, it.subtitle, it.image, link(it.link)) },
        )
        is SectionDto.Banner -> HomeSection.Banner(
            PromoBanner(dto.id, dto.overline, dto.title, dto.action, dto.image, link(dto.link)),
        )
        is SectionDto.GiftCard -> HomeSection.GiftCard(
            GiftCardPromo(dto.overline, dto.title, dto.action, dto.image, link(dto.link)),
        )
        is SectionDto.Subscribe -> HomeSection.Subscribe(
            SubscribeOffer(dto.headline, dto.text, dto.action, link(dto.link)),
        )
        is SectionDto.Unknown -> null
    }

    fun product(dto: ProductCardDto) = HomeProduct(
        id = dto.id,
        name = dto.name,
        imageUrl = dto.image,
        price = dto.price,
        oldPrice = dto.oldPrice,
        discountPercent = dto.discountPercent,
        tag = dto.label,
    )

    private fun link(string: String): HomeLink = when (val link = DeepLink.parse(string)) {
        is DeepLink.Product -> HomeLink.Product(link.id)
        is DeepLink.Collection -> HomeLink.Collection(link.id, link.title)
        null -> throw InvalidLink(string)
    }
}
