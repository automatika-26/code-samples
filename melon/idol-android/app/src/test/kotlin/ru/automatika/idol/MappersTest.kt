package ru.automatika.idol

import kotlinx.coroutines.test.runTest
import ru.automatika.idol.adapters.HomeFeedMapper
import ru.automatika.idol.adapters.ProductMapper
import ru.automatika.idol.catalog.BundledHttpClient
import ru.automatika.idol.catalog.CatalogService
import ru.automatika.idol.catalog.HomeFeedDto
import ru.automatika.idol.catalog.SectionDto
import ru.automatika.idol.feature.home.domain.HomeLink
import ru.automatika.idol.feature.home.domain.HomeSection
import ru.automatika.idol.feature.product.domain.DeliveryOption
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs

class MappersTest {
    private val catalog = CatalogService(BundledHttpClient(), BundledHttpClient.CATALOG_BASE_URL)

    @Test
    fun homeFeed_mapsEverySectionOfFixture() = runTest {
        val feed = HomeFeedMapper.map(catalog.homeFeed())

        assertEquals(
            listOf(
                HomeSection.Hero::class, HomeSection.Audiences::class, HomeSection.Categories::class,
                HomeSection.ProductRail::class, HomeSection.Shoot::class, HomeSection.Tiles::class,
                HomeSection.Banner::class, HomeSection.ProductRail::class, HomeSection.GiftCard::class,
                HomeSection.Subscribe::class,
            ),
            feed.sections.map { it::class },
        )
        val hero = assertIs<HomeSection.Hero>(feed.sections.first())
        assertEquals(HomeLink.Collection("sale", "Распродажа"), hero.banner.link)
    }

    @Test
    fun homeFeed_skipsSectionWithBrokenLink() {
        val dto = HomeFeedDto(
            listOf(
                SectionDto.Subscribe("−10%", "Текст", "Подписаться", link = "https://not-idol"),
                SectionDto.Audiences(listOf(SectionDto.Audiences.Item("women", "Женщинам"))),
            ),
        )

        val feed = HomeFeedMapper.map(dto)

        assertEquals(listOf(HomeSection.Audiences::class), feed.sections.map { it::class })
    }

    @Test
    fun product_mapsArgentFixture() = runTest {
        val product = ProductMapper.map(catalog.product("ID6421148703"))

        assertEquals("Платье Argent из вискозы", product.name)
        assertEquals(true, product.isNew)
        assertEquals(listOf("XS", "S", "M", "L", "XL"), product.sizes.map { it.id })
        assertEquals("XS и XL закончились — сообщим, когда появятся", product.soldOutHint)
        assertEquals(DeliveryOption.Cost.Free, product.delivery.options.first().cost)
        assertEquals(1, product.measurements.rows.first().number)
        assertEquals(29980, product.wholeLook?.total)
    }
}
