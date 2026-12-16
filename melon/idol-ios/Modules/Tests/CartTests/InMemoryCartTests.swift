import Cart
import Testing

@Suite("InMemoryCart")
struct InMemoryCartTests {
    @Test
    func add_newLines_returnsTotalItemCount() async {
        let sut = InMemoryCart()

        let count = await sut.add([line("dress", size: "S"), line("sandals", size: nil)])

        #expect(count == 2)
        #expect(await sut.lines().map(\.sku) == ["dress", "sandals"])
    }

    @Test
    func add_sameProductAndSize_increasesQuantity() async {
        let sut = InMemoryCart()

        await sut.add([line("dress", size: "S")])
        let count = await sut.add([line("dress", size: "S")])

        #expect(count == 2)
        #expect(await sut.lines().count == 1)
        #expect(await sut.lines().first?.quantity == 2)
    }

    @Test
    func add_sameProductOtherSize_addsSeparateLine() async {
        let sut = InMemoryCart()

        await sut.add([line("dress", size: "S")])
        await sut.add([line("dress", size: "M")])

        #expect(await sut.lines().map(\.size) == ["S", "M"])
    }

    private func line(_ sku: String, size: String?) -> CartLine {
        CartLine(sku: sku, title: sku, size: size, unitPrice: 100)
    }
}
