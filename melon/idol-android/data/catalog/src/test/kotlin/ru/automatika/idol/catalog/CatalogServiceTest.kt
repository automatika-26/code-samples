package ru.automatika.idol.catalog

import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertTrue

class CatalogServiceTest {
    @Test
    fun homeFeed_requestsHomeEndpoint() = runTest {
        val client = SpyClient("""{"sections":[]}""")
        val sut = CatalogService(client, "https://api.example/")

        sut.homeFeed()

        assertEquals(listOf("https://api.example/v1/home"), client.requested)
    }

    @Test
    fun homeFeed_unknownSectionType_decodesAsUnknown() = runTest {
        val sut = CatalogService(SpyClient("""{"sections":[{"type":"stories","items":[1,2]}]}"""), "x://")

        val feed = sut.homeFeed()

        assertEquals(listOf<SectionDto>(SectionDto.Unknown("stories")), feed.sections)
    }

    @Test
    fun bundledBackend_servesHomeFixture() = runTest {
        val feed = CatalogService(BundledHttpClient(), BundledHttpClient.CATALOG_BASE_URL).homeFeed()

        assertEquals(10, feed.sections.size)
        assertIs<SectionDto.Hero>(feed.sections.first())
        assertTrue(feed.sections.none { it is SectionDto.Unknown })
    }

    @Test
    fun bundledBackend_servesArgentFixture() = runTest {
        val product = CatalogService(BundledHttpClient(), BundledHttpClient.CATALOG_BASE_URL).product("ID6421148703")

        assertEquals("Платье Argent из вискозы", product.name)
        assertEquals(8, product.images.size)
        assertNotNull(product.look)
    }

    @Test
    fun bundledBackend_missingProduct_throwsNotFound() = runTest {
        val sut = CatalogService(BundledHttpClient(), BundledHttpClient.CATALOG_BASE_URL)

        assertFailsWith<HttpError.NotFound> { sut.product("NOPE") }
    }

    @Test
    fun bundledBackend_servesEveryMediaReferencedByFixtures() = runTest {
        val client = BundledHttpClient()
        val fixtures = listOf("bundle://catalog/v1/home", "bundle://catalog/v1/products/ID6421148703")
        val media = fixtures
            .flatMap { Regex("bundle://media/[^\"]+").findAll(client.get(it).decodeToString()).map { m -> m.value }.toList() }
            .toSet()

        assertTrue(media.size > 20)
        for (url in media) {
            assertTrue(client.get(url).isNotEmpty(), url)
        }
    }

    @Test
    fun bundledBackend_rejectsPathTraversal() {
        assertEquals(null, BundledHttpClient.resourcePath("bundle://media/../fixtures/v1/home.json"))
    }

    private class SpyClient(private val body: String) : HttpClient {
        val requested = mutableListOf<String>()

        override suspend fun get(url: String): ByteArray {
            requested += url
            return body.encodeToByteArray()
        }
    }
}
