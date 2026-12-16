package ru.automatika.idol.adapters

import ru.automatika.idol.catalog.CatalogService
import ru.automatika.idol.catalog.ProductCardDto
import ru.automatika.idol.catalog.ProductDto
import ru.automatika.idol.feature.product.domain.Delivery
import ru.automatika.idol.feature.product.domain.DeliveryOption
import ru.automatika.idol.feature.product.domain.Feature
import ru.automatika.idol.feature.product.domain.InfoSection
import ru.automatika.idol.feature.product.domain.Measurements
import ru.automatika.idol.feature.product.domain.ProductDetails
import ru.automatika.idol.feature.product.domain.ProductLoading
import ru.automatika.idol.feature.product.domain.ProductSummary
import ru.automatika.idol.feature.product.domain.SizeOption
import ru.automatika.idol.feature.product.domain.WholeLook

/** Адаптер: [CatalogService] → порт экрана товара [ProductLoading]. */
class ProductLoaderAdapter(private val service: CatalogService) : ProductLoading {
    override suspend fun loadProduct(id: String): ProductDetails = ProductMapper.map(service.product(id))
}

object ProductMapper {
    class UnknownValue(val field: String, val value: String) : IllegalArgumentException("Unknown $field: $value")

    fun map(dto: ProductDto) = ProductDetails(
        id = dto.id,
        article = dto.article,
        name = dto.name,
        shareUrl = dto.url,
        isNew = "Новинка" in dto.labels,
        price = dto.price,
        oldPrice = dto.oldPrice,
        discountPercent = dto.discountPercent,
        bonusPoints = dto.bonusPoints,
        gallery = dto.images,
        colorName = dto.color,
        sizes = dto.sizes.map { SizeOption(it.int, it.ru, it.chest, it.waist, it.hips, isAvailable = it.inStock) },
        fitNote = dto.fitNote,
        storesCount = dto.storesCount,
        delivery = Delivery(
            region = dto.delivery.region,
            options = dto.delivery.options.map {
                DeliveryOption(
                    kind = deliveryKind(it.kind),
                    title = it.title,
                    eta = it.eta,
                    cost = if (it.priceFrom == 0) DeliveryOption.Cost.Free else DeliveryOption.Cost.From(it.priceFrom),
                )
            },
        ),
        description = dto.description,
        // Иконку, которой приложение не знает, проще не показывать, чем падать.
        features = dto.features.mapNotNull { feature -> featureIcon(feature.icon)?.let { Feature(it, feature.title) } },
        measurements = Measurements(
            diagramUrl = dto.measurements.diagram,
            sizeId = dto.measurements.size,
            modelHeight = dto.measurements.height,
            rows = dto.measurements.rows.mapIndexed { index, row -> Measurements.Row(index + 1, row.title, row.cm) },
        ),
        composition = dto.composition,
        care = dto.care,
        infoSections = dto.info.map { InfoSection(it.id, it.title, it.body) },
        wholeLook = dto.look?.let { look -> WholeLook(look.image, look.items.map(::summary)) },
        pairsWith = dto.pairsWith.map(::summary),
        similar = dto.similar.map(::summary),
    )

    fun summary(dto: ProductCardDto) = ProductSummary(
        id = dto.id,
        name = dto.name,
        imageUrl = dto.image,
        price = dto.price,
        oldPrice = dto.oldPrice,
        discountPercent = dto.discountPercent,
        tag = dto.label,
    )

    private fun deliveryKind(value: String) = when (value) {
        "courier" -> DeliveryOption.Kind.Courier
        "express" -> DeliveryOption.Kind.Express
        "pickup_point" -> DeliveryOption.Kind.PickupPoint
        "store" -> DeliveryOption.Kind.Store
        else -> throw UnknownValue("delivery.kind", value)
    }

    private fun featureIcon(value: String) = when (value) {
        "fabric" -> Feature.Icon.Fabric
        "collar" -> Feature.Icon.Collar
        "zipper" -> Feature.Icon.Zipper
        else -> null
    }
}
