package ru.automatika.idol.cart

import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals

class InMemoryCartTest {
    @Test
    fun add_newLines_returnsTotalItemCount() = runTest {
        val sut = InMemoryCart()

        val count = sut.add(listOf(line("A", "S"), line("B", null, quantity = 2)))

        assertEquals(3, count)
    }

    @Test
    fun add_sameProductAndSize_increasesQuantity() = runTest {
        val sut = InMemoryCart()
        sut.add(listOf(line("A", "S")))

        sut.add(listOf(line("A", "S")))

        assertEquals(listOf(line("A", "S", quantity = 2)), sut.lines())
    }

    @Test
    fun add_sameProductOtherSize_addsSeparateLine() = runTest {
        val sut = InMemoryCart()
        sut.add(listOf(line("A", "S")))

        sut.add(listOf(line("A", "M")))

        assertEquals(2, sut.lines().size)
    }

    private fun line(sku: String, size: String?, quantity: Int = 1) =
        CartLine(sku = sku, title = "Товар $sku", size = size, unitPrice = 1000, quantity = quantity)
}
