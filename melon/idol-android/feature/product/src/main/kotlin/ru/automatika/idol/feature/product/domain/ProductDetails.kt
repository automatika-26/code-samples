package ru.automatika.idol.feature.product.domain

/**
 * Карточка товара так, как её видит экран. Модель своя у фичи:
 * формат API может меняться, экран — нет.
 */
data class ProductDetails(
    val id: String,
    val article: String,
    val name: String,
    val shareUrl: String?,
    val isNew: Boolean,
    val price: Int,
    val oldPrice: Int?,
    val discountPercent: Int?,
    val bonusPoints: Int,
    val gallery: List<String>,
    val colorName: String,
    val sizes: List<SizeOption>,
    val fitNote: String,
    val storesCount: Int,
    val delivery: Delivery,
    val description: String,
    val features: List<Feature>,
    val measurements: Measurements,
    val composition: String,
    val care: List<String>,
    val infoSections: List<InfoSection>,
    val wholeLook: WholeLook?,
    val pairsWith: List<ProductSummary>,
    val similar: List<ProductSummary>,
) {
    /** «XS и XL закончились — сообщим, когда появятся». */
    val soldOutHint: String?
        get() {
            val soldOut = sizes.filterNot { it.isAvailable }.map { it.id }
            val last = soldOut.lastOrNull() ?: return null
            val list = if (soldOut.size == 1) last else soldOut.dropLast(1).joinToString(", ") + " и " + last
            val verb = if (soldOut.size == 1) "закончился" else "закончились"
            return "$list $verb — сообщим, когда появятся"
        }

    fun size(id: String?): SizeOption? = sizes.firstOrNull { it.id == id }
}

data class SizeOption(
    /** Международное обозначение: XS, S, M… */
    val id: String,
    val ru: String,
    val chest: Int,
    val waist: Int,
    val hips: Int,
    val isAvailable: Boolean,
)

data class Delivery(val region: String, val options: List<DeliveryOption>)

data class DeliveryOption(val kind: Kind, val title: String, val eta: String, val cost: Cost) {
    enum class Kind { Courier, Express, PickupPoint, Store }

    sealed interface Cost {
        data object Free : Cost
        data class From(val amount: Int) : Cost
    }
}

data class Feature(val icon: Icon, val title: String) {
    enum class Icon { Fabric, Collar, Zipper }
}

data class Measurements(
    val diagramUrl: String?,
    val sizeId: String,
    val modelHeight: Int,
    val rows: List<Row>,
) {
    data class Row(val number: Int, val title: String, val centimeters: Int)
}

data class InfoSection(val id: String, val title: String, val body: String)

data class WholeLook(val photoUrl: String?, val items: List<ProductSummary>) {
    val total: Int get() = items.sumOf { it.price }
}

data class ProductSummary(
    val id: String,
    val name: String,
    val imageUrl: String?,
    val price: Int,
    val oldPrice: Int?,
    val discountPercent: Int?,
    val tag: String?,
)
