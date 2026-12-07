//
//  GymsharkStoreAppTests.swift
//  GymsharkStoreAppTests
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

    func test_RefreshProducts_ReturnsEmptyArray() async {

        mockRepository.productsToReturn = []

        await sut.refreshProducts()

        XCTAssertTrue(sut.products.isEmpty)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_LoadProducts_DoesNotRefetchAfterEmptyResponse() async {
        mockRepository.productsToReturn = []

        await sut.loadProducts()
        await sut.loadProducts()

        XCTAssertEqual(mockRepository.fetchProductsCallCount, 1)
        XCTAssertTrue(sut.products.isEmpty)
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - Network Error

    func test_LoadProducts_HandlesNetworkError() async {

        mockRepository.shouldThrowError = true

        await sut.loadProducts()

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Retry

    func test_loadProducts_retriesAfterNetworkFailure() async {

        mockRepository.shouldThrowError = true

        await sut.loadProducts()

        XCTAssertNotNil(sut.errorMessage)

        mockRepository.shouldThrowError = false

        await sut.refreshProducts()

        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)

        XCTAssertEqual(
            mockRepository.fetchProductsCallCount,
            2
        )
    }
    
    func test_RefreshProducts_ClearsPreviousError() async {
        mockRepository.shouldThrowError = true

        await sut.refreshProducts()

        XCTAssertNotNil(sut.errorMessage)

        mockRepository.shouldThrowError = false

        await sut.refreshProducts()

        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockRepository.fetchProductsCallCount, 2)
    }

    // MARK: - Repository Calls

    func test_LoadProducts_CallsRepositoryOnce() async {

        await sut.loadProducts()

        XCTAssertEqual(
            mockRepository.fetchProductsCallCount,
            1
        )
    }

    // MARK: - Load vs Refresh

    func test_LoadProducts_SkipsWhenAlreadyLoaded() async throws {
        mockRepository.productsToReturn = try TestData.products()

        await sut.loadProducts()
        XCTAssertFalse(sut.products.isEmpty)

        await sut.loadProducts()

        XCTAssertEqual(mockRepository.fetchProductsCallCount, 1)
    }

    func test_RefreshProducts_AlwaysRefetches() async throws {
        mockRepository.productsToReturn = try TestData.products()

        await sut.refreshProducts()
        XCTAssertFalse(sut.products.isEmpty)

        await sut.refreshProducts()

        XCTAssertEqual(mockRepository.fetchProductsCallCount, 2)
    }

    // MARK: - Successful Load

    func test_LoadProducts_PopulatesProducts() async throws {
        mockRepository.productsToReturn = try TestData.products()

        await sut.loadProducts()

        XCTAssertEqual(sut.products.count, 5)
        XCTAssertEqual(
            sut.products.first?.title,
            "Flex High Waisted Leggings"
        )

        XCTAssertEqual(
            sut.products.first?.colour,
            "Atlas Blue Marl"
        )

        XCTAssertEqual(
            sut.products.first?.sku,
            "B1A2Q"
        )
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Search

    func test_SearchMatches_TitleCaseInsensitively() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "FLEX"

        XCTAssertEqual(sut.filteredProducts.count, 1)
        XCTAssertEqual(
            sut.filteredProducts.first?.title,
            "Flex High Waisted Leggings"
        )
    }

    func test_SearchMatchesColour() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "black"

        XCTAssertEqual(sut.filteredProducts.count, 2)
    }

    func test_Search_WithNoMatchReturnsEmpty() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "xyz"

        XCTAssertTrue(sut.filteredProducts.isEmpty)
    }

    func test_WhitespaceSearch_ReturnsAll() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "   "

        XCTAssertEqual(sut.filteredProducts.count, 5)
    }

    func test_EmptySearchReturns_AllProducts() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = ""

        XCTAssertEqual(sut.filteredProducts.count, 5)
    }

    func test_Search_TrimsWhitespace() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "  black  "

        XCTAssertEqual(sut.filteredProducts.count, 2)
    }

    // MARK: - Error Edge Cases

    func test_FailedRefresh_KeepsExistingProducts() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        mockRepository.shouldThrowError = true
        await sut.refreshProducts()

        XCTAssertEqual(sut.products.count, 5)
        XCTAssertNotNil(sut.errorMessage)
    }

    func test_CancellationDoesNot_SetErrorMessage() async {
        mockRepository.errorToThrow = CancellationError()

        await sut.refreshProducts()

        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    func test_URLCancelledDoesNot_SetErrorMessage() async {
        mockRepository.errorToThrow = URLError(.cancelled)

        await sut.refreshProducts()

        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    func test_ClearSearch_ReturnsAllProducts() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "FLEX"
        XCTAssertEqual(sut.filteredProducts.count, 1)

        sut.clearSearch()
        
        XCTAssertEqual(sut.searchText, "")
        XCTAssertEqual(sut.filteredProducts.count, 5)
    }

    func test_Search_MatchesMixedCase() async throws {
        mockRepository.productsToReturn = try TestData.products()
        await sut.loadProducts()

        sut.searchText = "fLeX"

        XCTAssertEqual(sut.filteredProducts.count, 1)
    }

    func test_LoadProducts_CanRetryAfterFailure() async throws {
        mockRepository.shouldThrowError = true

        await sut.loadProducts()

        XCTAssertNotNil(sut.errorMessage)

        mockRepository.shouldThrowError = false
        mockRepository.productsToReturn = try TestData.products()

        await sut.loadProducts()

        XCTAssertEqual(sut.products.count, 5)
        XCTAssertNil(sut.errorMessage)
        XCTAssertEqual(mockRepository.fetchProductsCallCount, 2)
    }

    func test_RefreshProducts_HandlesUnexpectedError() async {
        mockRepository.errorToThrow = NSError(
            domain: "TestError",
            code: 500,
            userInfo: [
                NSLocalizedDescriptionKey: "Something went wrong"
            ]
        )

        await sut.refreshProducts()

        XCTAssertEqual(
            sut.errorMessage,
            "Something went wrong"
        )
        XCTAssertFalse(sut.isLoading)
    }
}
