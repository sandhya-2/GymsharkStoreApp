//
//  ProductDetailViewModelTests.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 07/12/2026.
//

import XCTest

@testable import GymsharkStoreApp

@MainActor
final class ProductDetailViewModelTests: XCTestCase {

    private var product: Product!
    private var sut: ProductDetailViewModel!

    override func setUpWithError() throws {
        try super.setUpWithError()

        product = try XCTUnwrap(TestData.products().first)
        sut = ProductDetailViewModel(product: product)
    }

    override func tearDown() {
        sut = nil
        product = nil
        super.tearDown()
    }

    // MARK: - Product Information

    func test_Init_ExposesProductDetails() {
        XCTAssertEqual(sut.productTitle, product.title)
        XCTAssertEqual(sut.productColour, product.colour)
        XCTAssertEqual(sut.productDescription, product.description)
        XCTAssertEqual(sut.productImages.count, product.media.count)
        XCTAssertEqual(sut.isInStock, product.inStock)
    }

    func test_Price_UsesPriceFormatter() {
        XCTAssertEqual(sut.productPrice, PriceFormatter.format(product.price))
    }

    // MARK: - Labels

    func test_Labels_WhenNil_ReturnsEmptyArray() {
        var testProduct = product!
        testProduct.labels = nil

        let viewModel = ProductDetailViewModel(product: testProduct)

        XCTAssertEqual(viewModel.productLabels, [])
    }

    func test_Labels_WhenPresent_ReturnsThem() {
        var testProduct = product!
        testProduct.labels = ["New", "Sale"]

        let viewModel = ProductDetailViewModel(product: testProduct)

        XCTAssertEqual(viewModel.productLabels, ["New", "Sale"])
    }

    // MARK: - Sizes

    func test_AvailableSizes_ReturnsAllSizes() {
        XCTAssertEqual(sut.availableSizes.count, product.availableSizes.count)
    }

    func test_InStockSizes_ReturnsOnlyAvailable() {
        XCTAssertFalse(sut.inStockSizes.isEmpty)
        XCTAssertTrue(sut.inStockSizes.allSatisfy { $0.isAvailable })
        XCTAssertLessThanOrEqual(
            sut.inStockSizes.count,
            sut.availableSizes.count
        )
    }

    func test_IsInStock_WhenProductOutOfStock_ReturnsFalse() {
        var testProduct = product!
        testProduct.inStock = false

        XCTAssertFalse(ProductDetailViewModel(product: testProduct).isInStock)
    }

    func test_InStockSizes_WhenAllSizesUnavailable_ReturnsEmptyArray() {

        let viewModel = ProductDetailViewModel(
            product: makeProductWithUnavailableSizes()
        )

        XCTAssertFalse(viewModel.availableSizes.isEmpty)
        XCTAssertTrue(viewModel.inStockSizes.isEmpty)
    }

    // MARK: - Selection

    func test_Select_NothingSelectedInitially() {
        XCTAssertNil(sut.selectedSize)
        XCTAssertFalse(sut.hasSelectedSize)
    }

    func test_Select_AvailableSize_SetsSelectedSize() throws {
        let size = try XCTUnwrap(sut.inStockSizes.first)

        sut.selectSize(size)

        XCTAssertEqual(sut.selectedSize?.id, size.id)
        XCTAssertTrue(sut.hasSelectedSize)
    }

    func test_Select_OutOfStockSize_IsIgnored() throws {
        let viewModel = ProductDetailViewModel(
            product: makeProductWithUnavailableSizes()
        )
        let outOfStock = try XCTUnwrap(viewModel.availableSizes.first)

        viewModel.selectSize(outOfStock)

        XCTAssertNil(viewModel.selectedSize)
        XCTAssertFalse(viewModel.hasSelectedSize)
    }

    func test_Select_OutOfStockSize_KeepsPreviousSelection() throws {
        var testProduct = product!
        try XCTSkipIf(testProduct.availableSizes.count < 2, "Need two sizes")

        testProduct.availableSizes[0].inStock = true
        testProduct.availableSizes[0].inventoryQuantity = 1
        testProduct.availableSizes[1].inStock = false
        testProduct.availableSizes[1].inventoryQuantity = 0

        let viewModel = ProductDetailViewModel(product: testProduct)
        let available = testProduct.availableSizes[0]
        let outOfStock = testProduct.availableSizes[1]

        viewModel.selectSize(available)
        viewModel.selectSize(outOfStock)

        XCTAssertEqual(viewModel.selectedSize?.id, available.id)
    }

    func test_Select_AnotherSize_ReplacesSelection() throws {
        let sizes = sut.inStockSizes
        try XCTSkipIf(sizes.count < 2, "Need two in-stock sizes")

        sut.selectSize(sizes[0])
        sut.selectSize(sizes[1])

        XCTAssertEqual(sut.selectedSize?.id, sizes[1].id)
    }

    func test_ClearSelectedSize_ResetsSelection() throws {
        sut.selectSize(try XCTUnwrap(sut.inStockSizes.first))

        sut.clearSelectedSize()

        XCTAssertNil(sut.selectedSize)
        XCTAssertFalse(sut.hasSelectedSize)
    }

    func test_ClearSelectedSize_WhenNothingSelected_RemainsNil() {
        sut.clearSelectedSize()

        XCTAssertNil(sut.selectedSize)
        XCTAssertFalse(sut.hasSelectedSize)
    }

    func test_ProductImages_ReturnsProductMedia() {
        XCTAssertEqual(sut.productImages, product.media)
    }

    // MARK: - Test Helpers

    private func makeProductWithUnavailableSizes() -> Product {
        var copy = product!
        copy.availableSizes = product.availableSizes.map { variant in
            var unavailable = variant
            unavailable.inStock = false
            unavailable.inventoryQuantity = 0
            return unavailable
        }
        return copy
    }
}
