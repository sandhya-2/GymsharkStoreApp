//
//  APIClientTests.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 07/12/2026.
//

import XCTest

@testable import GymsharkStoreApp

@MainActor
final class APIClientTests: XCTestCase {

    private var mockNetwork: MockNetworkManager!
    private var sut: APIClient!

    override func setUp() {
        super.setUp()

        mockNetwork = MockNetworkManager()
        sut = APIClient(networkManager: mockNetwork)
    }

    override func tearDown() {
        sut = nil
        mockNetwork = nil

        super.tearDown()
    }

    // MARK: - Success

    func test_FetchProductsDecodes_Data() async throws {
        let products = try await sut.fetchProducts()

        XCTAssertEqual(products.count, 5)
    }

    func testFetchProductsMapsFieldsFromSampleData() async throws {
        let products = try await sut.fetchProducts()

        XCTAssertEqual(products.first?.title, "Flex High Waisted Leggings")
        XCTAssertEqual(products.first?.colour, "Atlas Blue Marl")
        XCTAssertEqual(products.first?.sku, "B1A2Q")
    }

    func testFetchProductsRequestsProductsEndpointOnce() async throws {
        _ = try await sut.fetchProducts()

        XCTAssertEqual(mockNetwork.getCallCount, 1)
        XCTAssertEqual(
            mockNetwork.lastRequestedURL?.absoluteString,
            APIConfiguration.productsEndpoint
        )
    }

    // MARK: - Empty Response

    func testFetchProductsThrowsEmptyResponseWhenDataIsEmpty() async {
        mockNetwork.dataToReturn = Data()

        do {
            _ = try await sut.fetchProducts()
            XCTFail("Expected emptyResponse")
        } catch let error as APIError {
            guard case .emptyResponse = error else {
                return XCTFail("Expected emptyResponse, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchProductsReturnsEmptyArrayWhenHitsIsEmpty() async throws {
        mockNetwork.dataToReturn = Data(#"{"hits": []}"#.utf8)

        let products = try await sut.fetchProducts()

        XCTAssertTrue(products.isEmpty)
    }

    // MARK: - Decoding Errors

    func testFetchProductsThrowsDecodingErrorForMalformedJSON() async {
        mockNetwork.dataToReturn = Data("not json".utf8)

        do {
            _ = try await sut.fetchProducts()
            XCTFail("Expected decodingError")
        } catch let error as APIError {
            guard case .decodingError = error else {
                return XCTFail("Expected decodingError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchProductsThrowsDecodingErrorWhenHitsMissing() async {
        mockNetwork.dataToReturn = Data("{}".utf8)

        do {
            _ = try await sut.fetchProducts()
            XCTFail("Expected decodingError")
        } catch let error as APIError {
            guard case .decodingError = error else {
                return XCTFail("Expected decodingError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Network Errors

    func testFetchProductsPropagatesNetworkError() async {
        mockNetwork.errorToThrow = APIError.networkError(
            URLError(.notConnectedToInternet)
        )

        do {
            _ = try await sut.fetchProducts()
            XCTFail("Expected networkError")
        } catch let error as APIError {
            guard case .networkError(let underlying) = error else {
                return XCTFail("Expected networkError, got \(error)")
            }
            XCTAssertEqual(
                (underlying as? URLError)?.code,
                .notConnectedToInternet
            )
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchProductsPropagatesHTTPError() async {
        mockNetwork.errorToThrow = APIError.httpError(statusCode: 500)

        do {
            _ = try await sut.fetchProducts()
            XCTFail("Expected httpError")
        } catch let error as APIError {
            guard case .httpError(let statusCode) = error else {
                return XCTFail("Expected httpError, got \(error)")
            }
            XCTAssertEqual(statusCode, 500)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchProductsDoesNotRetryAfterFailure() async {
        mockNetwork.errorToThrow = APIError.invalidResponse

        _ = try? await sut.fetchProducts()

        XCTAssertEqual(mockNetwork.getCallCount, 1)
    }
}
