package ru.automatika.idol

import ru.automatika.idol.adapters.DeepLink
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class DeepLinkTest {
    @Test
    fun parsesProduct() {
        assertEquals(DeepLink.Product("ID6421148703"), DeepLink.parse("idol://product/ID6421148703"))
    }

    @Test
    fun parsesCollection_withRawAndEncodedTitle() {
        assertEquals(
            DeepLink.Collection("outerwear", "Верхняя одежда"),
            DeepLink.parse("idol://collection/outerwear?title=Верхняя одежда"),
        )
        assertEquals(
            DeepLink.Collection("sale", "Sale −50%"),
            DeepLink.parse("idol://collection/sale?title=Sale%20%E2%88%9250%25"),
        )
    }

    @Test
    fun collectionWithoutTitle_usesId() {
        assertEquals(DeepLink.Collection("new", "new"), DeepLink.parse("idol://collection/new"))
    }

    @Test
    fun rejectsUnsupportedLinks() {
        for (link in listOf("https://idol.ru/product/1", "idol://unknown/1", "idol://product", "не ссылка")) {
            assertNull(DeepLink.parse(link), link)
        }
    }
}
