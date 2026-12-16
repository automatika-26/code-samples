package ru.automatika.idol.feature.product

import ru.automatika.idol.feature.product.domain.Delivery
import ru.automatika.idol.feature.product.domain.Measurements
import ru.automatika.idol.feature.product.domain.ProductDetails
import ru.automatika.idol.feature.product.domain.ProductSummary
import ru.automatika.idol.feature.product.domain.SizeOption
import ru.automatika.idol.feature.product.domain.WholeLook

internal fun summary(id: String, price: Int) =
    ProductSummary(id = id, name = "Вещь $id", imageUrl = null, price = price, oldPrice = null, discountPercent = null, tag = null)

internal fun product(
    sizes: List<SizeOption> = listOf(
        SizeOption("XS", "42", 84, 65, 92, isAvailable = false),
        SizeOption("S", "44", 88, 69, 96, isAvailable = true),
        SizeOption("M", "46", 92, 73, 100, isAvailable = true),
    ),
) = ProductDetails(
    id = "ID1",
    article = "ID1",
    name = "Платье",
    shareUrl = null,
    isNew = true,
    price = 16990,
    oldPrice = 25990,
    discountPercent = 35,
    bonusPoints = 850,
    gallery = listOf("a", "b", "c"),
    colorName = "Серебро",
    sizes = sizes,
    fitNote = "",
    storesCount = 9,
    delivery = Delivery("Москва", emptyList()),
    description = "",
    features = emptyList(),
    measurements = Measurements(null, "S", 170, emptyList()),
    composition = "",
    care = emptyList(),
    infoSections = emptyList(),
    wholeLook = WholeLook(null, listOf(summary("ID1", 16990), summary("ID2", 12990))),
    pairsWith = emptyList(),
    similar = emptyList(),
)
