//
//  ProductListViewModelTests.swift
//  GymsharkStoreAppTests
//
//  Created by admin on 04/12/2026.
//

import XCTest
@testable import GymsharkStoreApp

@MainActor
final class ProductListViewModelTests: XCTestCase {

    private var mockRepository: MockProductRepository!
    private var sut: ProductListViewModel!

    override func setUp() {
        super.setUp()

        mockRepository = MockProductRepository()

        sut = ProductListViewModel(
            repository: mockRepository
        )
    }

    override func tearDown() {
        sut = nil
        mockRepository = nil

        super.tearDown()
    }

    // MARK: - Empty Response

    func testLoadProductsReturnsEmptyArray() async {

        mockRepository.productsToReturn = []

        await sut.loadProducts()

        XCTAssertTrue(sut.products.isEmpty)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Network Error

    func testLoadProductsHandlesNetworkError() async {

        mockRepository.shouldThrowError = true

        await sut.loadProducts()

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Retry

    func testRetryAfterNetworkFailure() async {

        mockRepository.shouldThrowError = true

        await sut.loadProducts()

        XCTAssertNotNil(sut.errorMessage)

        mockRepository.shouldThrowError = false

        await sut.loadProducts()

        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)

        XCTAssertEqual(
            mockRepository.fetchProductsCallCount,
            2
        )
    }

    // MARK: - Repository Calls

    func testLoadProductsCallsRepositoryOnce() async {

        await sut.loadProducts()

        XCTAssertEqual(
            mockRepository.fetchProductsCallCount,
            1
        )
    }
}
