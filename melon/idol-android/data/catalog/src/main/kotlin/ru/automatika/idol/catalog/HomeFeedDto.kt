package ru.automatika.idol.catalog

import kotlinx.serialization.DeserializationStrategy
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonContentPolymorphicSerializer
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive

/**
 * Ответ `GET /v1/home`. Секции различаются полем `type`;
 * незнакомый тип декодируется в [SectionDto.Unknown], и старое приложение не падает на новой выдаче.
 */
@Serializable
data class HomeFeedDto(val sections: List<SectionDto>)

/** Ссылка из выдачи: `idol://product/ID6421148703`, `idol://collection/new?title=…`. */
typealias DeepLinkDto = String

@Serializable(with = SectionDtoSerializer::class)
sealed interface SectionDto {
    @Serializable
    data class Hero(
        val image: String? = null,
        val title: String,
        val subtitle: String,
        val action: String,
        val link: DeepLinkDto,
        val position: Int,
        val total: Int,
    ) : SectionDto

    @Serializable
    data class Audiences(val items: List<Item>) : SectionDto {
        @Serializable
        data class Item(val id: String, val title: String)
    }

    @Serializable
    data class Categories(val items: List<Item>) : SectionDto {
        @Serializable
        data class Item(
            val id: String,
            val title: String,
            val image: String? = null,
            val isSale: Boolean? = null,
            val link: DeepLinkDto,
        )
    }

    @Serializable
    data class ProductRail(
        val id: String,
        val title: String? = null,
        val subtitle: String? = null,
        val link: DeepLinkDto? = null,
        val products: List<ProductCardDto>,
    ) : SectionDto

    @Serializable
    data class Lookbook(
        val overline: String,
        val title: String,
        val subtitle: String,
        val image: String? = null,
        val featuredProductId: String,
        val shootTitle: String,
        val products: List<ProductCardDto>,
    ) : SectionDto

    @Serializable
    data class Tiles(val items: List<Item>) : SectionDto {
        @Serializable
        data class Item(
            val id: String,
            val title: String,
            val subtitle: String,
            val image: String? = null,
            val link: DeepLinkDto,
        )
    }

    @Serializable
    data class Banner(
        val id: String,
        val overline: String,
        val title: String,
        val action: String,
        val image: String? = null,
        val link: DeepLinkDto,
    ) : SectionDto

    @Serializable
    data class GiftCard(
        val overline: String,
        val title: String,
        val action: String,
        val image: String? = null,
        val link: DeepLinkDto,
    ) : SectionDto

    @Serializable
    data class Subscribe(
        val headline: String,
        val text: String,
        val action: String,
        val link: DeepLinkDto,
    ) : SectionDto

    @Serializable
    data class Unknown(val type: String) : SectionDto
}

/** Выбирает класс секции по полю `type`. */
internal object SectionDtoSerializer : JsonContentPolymorphicSerializer<SectionDto>(SectionDto::class) {
    override fun selectDeserializer(element: JsonElement): DeserializationStrategy<SectionDto> =
        when (element.jsonObject["type"]?.jsonPrimitive?.content) {
            "hero" -> SectionDto.Hero.serializer()
            "audiences" -> SectionDto.Audiences.serializer()
            "categories" -> SectionDto.Categories.serializer()
            "product_rail" -> SectionDto.ProductRail.serializer()
            "lookbook" -> SectionDto.Lookbook.serializer()
            "tiles" -> SectionDto.Tiles.serializer()
            "banner" -> SectionDto.Banner.serializer()
            "gift_card" -> SectionDto.GiftCard.serializer()
            "subscribe" -> SectionDto.Subscribe.serializer()
            else -> SectionDto.Unknown.serializer()
        }
}

@Serializable
data class ProductCardDto(
    val id: String,
    val name: String,
    val image: String? = null,
    val price: Int,
    val oldPrice: Int? = null,
    val discountPercent: Int? = null,
    val label: String? = null,
)
