package ru.automatika.idol.catalog

import kotlinx.serialization.Serializable

/** Ответ `GET /v1/products/{id}`. */
@Serializable
data class ProductDto(
    val id: String,
    val article: String,
    val name: String,
    val url: String? = null,
    val labels: List<String> = emptyList(),
    val price: Int,
    val oldPrice: Int? = null,
    val discountPercent: Int? = null,
    val bonusPoints: Int,
    val images: List<String>,
    val color: String,
    val sizes: List<SizeDto>,
    val fitNote: String,
    val storesCount: Int,
    val delivery: DeliveryDto,
    val description: String,
    val features: List<FeatureDto>,
    val measurements: MeasurementsDto,
    val composition: String,
    val care: List<String>,
    val info: List<InfoDto>,
    val look: LookDto? = null,
    val pairsWith: List<ProductCardDto> = emptyList(),
    val similar: List<ProductCardDto> = emptyList(),
) {
    @Serializable
    data class SizeDto(
        val int: String,
        val ru: String,
        val chest: Int,
        val waist: Int,
        val hips: Int,
        val inStock: Boolean,
    )

    @Serializable
    data class DeliveryDto(val region: String, val options: List<Option>) {
        @Serializable
        data class Option(
            val kind: String,
            val title: String,
            val eta: String,
            /** `0` — бесплатно, иначе «от N ₽». */
            val priceFrom: Int,
        )
    }

    @Serializable
    data class FeatureDto(val icon: String, val title: String)

    @Serializable
    data class MeasurementsDto(
        val diagram: String? = null,
        val size: String,
        val height: Int,
        val rows: List<Row>,
    ) {
        @Serializable
        data class Row(val title: String, val cm: Int)
    }

    @Serializable
    data class InfoDto(val id: String, val title: String, val body: String)

    @Serializable
    data class LookDto(val image: String? = null, val items: List<ProductCardDto>)
}
