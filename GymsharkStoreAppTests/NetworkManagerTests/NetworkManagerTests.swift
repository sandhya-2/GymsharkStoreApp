//
//  NetworkManagerTests.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 06/12/2026.
//

import XCTest

@testable import GymsharkStoreApp

@MainActor
final class NetworkManagerTests: XCTestCase {

    var networkManager: NetworkManager!
    var mockNetworking: MockNetworking!

    override func setUp() {
        super.setUp()
        mockNetworking = MockNetworking()
        networkManager = NetworkManager(urlSession: mockNetworking)
    }

    override func tearDown() {
        mockNetworking = nil
        networkManager = nil
        super.tearDown()
    }

    // MARK: - Successful API Response

    /* When API returns 200, it should return expected data */

    func test_GetFunction_WhenResponseIs200() async {

        // GIVEN
        let expectedData = "response".data(using: .utf8)!

        mockNetworking.mockData = expectedData

        mockNetworking.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        // WHEN
        do {
            let actualData = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            // THEN
            XCTAssertEqual(actualData, expectedData)

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    /* When API returns HTTP 404, get(url:) should throw an HTTP error */

    func test_GetFunction_WhenResponseIs404() async {

        // GIVEN
        let data = "response".data(using: .utf8)!
        mockNetworking.mockData = data
        mockNetworking.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )

        //WHEN
        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            XCTFail("Expected HTTP 404 error")
        } catch let error as APIError {
            // THEN
            guard case .httpError(let statusCode) = error else {
                return XCTFail("Expected HTTP error")
            }

            XCTAssertEqual(statusCode, 404)

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Network Error

    /*When network request fails, it should throw a network error*/
    func test_GetFunction_WhenNetworkRequestFails() async {

        //GIVEN
        mockNetworking.error = URLError(.badURL)

        //WHEN
        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            XCTFail("Expected network error")

        } catch let error as APIError {

            // THEN
            guard case .networkError(let underlyingError) = error else {
                return XCTFail("Expected network error")
            }

            XCTAssertEqual(
                (underlyingError as? URLError)?.code,
                .badURL
            )
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Server Error

    /* When API returns 500, it should throw an HTTP error with status code 500 */
    func test_GetFunction_WhenResponseIs500() async {

        // GIVEN
        mockNetworking.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 500,
            httpVersion: nil,
            headerFields: nil
        )

        // WHEN
        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            XCTFail("Expected HTTP 500 error")

        } catch let error as APIError {

            // THEN
            guard case .httpError(let statusCode) = error else {
                return XCTFail("Expected HTTP error")
            }

            XCTAssertEqual(statusCode, 500)

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Invalid Response
    /* When response is not an HTTPURLResponse, it should throw invalidResponse*/

    func test_GetFunction_WhenResponseIsInvalid() async {

        // GIVEN
        mockNetworking.mockResponse = URLResponse(
            url: URL(string: "https://example.com")!,
            mimeType: nil,
            expectedContentLength: 0,
            textEncodingName: nil
        )

        // WHEN
        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            XCTFail("Expected invalid response error")

        } catch let error as APIError {

            // THEN
            guard case .invalidResponse = error else {
                return XCTFail("Expected invalid response")
            }

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Successful 2xx Response
    /* Testing 201 confirms that you're not accidentally accepting only 200 */

    func test_GetFunction_WhenResponseIs201() async {

        // GIVEN
        let expectedData = "created".data(using: .utf8)!

        mockNetworking.mockData = expectedData

        mockNetworking.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 201,
            httpVersion: nil,
            headerFields: nil
        )

        // WHEN
        do {
            let actualData = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            // THEN
            XCTAssertEqual(actualData, expectedData)

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    /* When API returns 299, it should return expected data
       because 299 is within the successful 2xx range */

    func test_GetFunction_WhenResponseIs299() async {

        // GIVEN
        let expectedData = "response".data(using: .utf8)!

        mockNetworking.mockData = expectedData

        mockNetworking.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 299,
            httpVersion: nil,
            headerFields: nil
        )

        // WHEN
        do {
            let actualData = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            // THEN
            XCTAssertEqual(actualData, expectedData)

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    /* When API returns 300, it should throw HTTP error
       because 300 is outside the successful 2xx range */

    func test_GetFunction_WhenResponseIs300() async {

        // GIVEN
        mockNetworking.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 300,
            httpVersion: nil,
            headerFields: nil
        )

        // WHEN
        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )

            XCTFail("Expected HTTP 300 error")

        } catch let error as APIError {

            // THEN
            guard case .httpError(let statusCode) = error else {
                return XCTFail("Expected HTTP error")
            }

            XCTAssertEqual(statusCode, 300)

        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_Get_WhenURLCancelled_ThrowsCancellationError() async {
        mockNetworking.error = URLError(.cancelled)

        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )
            XCTFail("Expected cancellation")
        } catch is CancellationError {
            
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_GetFunction_WhenTaskIsCancelled_RethrowsCancellationError() async
    {
        mockNetworking.error = CancellationError()

        do {
            _ = try await networkManager.get(
                url: URL(string: "https://example.com")!
            )
            XCTFail("Expected cancellation")
        } catch is CancellationError {
            // expected
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

}
