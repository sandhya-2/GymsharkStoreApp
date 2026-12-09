//
//  ImageLoaderTests.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 8/12/2026.
//

import XCTest

@testable import GymsharkStoreApp

@MainActor
final class ImageLoaderTests: XCTestCase {

    private var sut: ImageLoader!
    private var mockNetworking: MockNetworking!

    override func setUp() {
        super.setUp()

        mockNetworking = MockNetworking()
        sut = ImageLoader(session: mockNetworking)
    }

    override func tearDown() {
        sut.clearCache()

        sut = nil
        mockNetworking = nil

        super.tearDown()
    }

    // MARK: - Missing URL

    func test_LoadImage_WithMissingURL_ReturnsNil() async {

        let image = await sut.loadImage(from: nil)

        XCTAssertNil(image)
        XCTAssertEqual(mockNetworking.requestCount, 0)
    }

    // MARK: - Successful Image Download

    func test_LoadImage_WithValidImage_ReturnsImage() async throws {

        mockNetworking.mockData = try makeImageData()
        mockNetworking.mockResponse = makeResponse(
            statusCode: 200,
            mimeType: "image/png"
        )

        let image = await sut.loadImage(from: testURL)

        XCTAssertNotNil(image)
        XCTAssertEqual(image?.size, CGSize(width: 10, height: 10))
        XCTAssertEqual(mockNetworking.requestCount, 1)
    }

    // MARK: - HTTP Error

    func test_LoadImage_With404Response_ReturnsNil() async {

        mockNetworking.mockResponse = makeResponse(
            statusCode: 404,
            mimeType: "image/png"
        )

        let image = await sut.loadImage(from: testURL)

        XCTAssertNil(image)
    }

    // MARK: - Invalid MIME Type

    func test_LoadImage_WithInvalidMIMEType_ReturnsNil() async {

        mockNetworking.mockData = Data("<html>Error</html>".utf8)
        mockNetworking.mockResponse = makeResponse(
            statusCode: 200,
            mimeType: "text/html"
        )

        let image = await sut.loadImage(from: testURL)

        XCTAssertNil(image)
    }

    // MARK: - Invalid Image Data

    func test_LoadImage_WithInvalidImageData_ReturnsNil() async {

        mockNetworking.mockData = Data("Invalid image".utf8)
        mockNetworking.mockResponse = makeResponse(
            statusCode: 200,
            mimeType: "image/png"
        )

        let image = await sut.loadImage(from: testURL)

        XCTAssertNil(image)
    }

    // MARK: - Empty Image Data

    func test_LoadImage_WithEmptyImageData_ReturnsNil() async {

        mockNetworking.mockData = Data()
        mockNetworking.mockResponse = makeResponse(
            statusCode: 200,
            mimeType: "image/png"
        )

        let image = await sut.loadImage(from: testURL)

        XCTAssertNil(image)
    }

    // MARK: - Network Error

    func test_LoadImage_WithNetworkError_ReturnsNil() async {

        mockNetworking.error = URLError(.notConnectedToInternet)

        let image = await sut.loadImage(from: testURL)

        XCTAssertNil(image)
    }

    // MARK: - Image Caching

    func test_LoadImage_CachesImage() async throws {

        mockNetworking.mockData = try makeImageData()
        mockNetworking.mockResponse = makeResponse(
            statusCode: 200,
            mimeType: "image/png"
        )

        let firstImage = await sut.loadImage(from: testURL)
        let secondImage = await sut.loadImage(from: testURL)

        XCTAssertNotNil(firstImage)
        XCTAssertNotNil(secondImage)

        XCTAssertEqual(mockNetworking.requestCount, 1)
    }

    // MARK: - Clear Cache

    func test_ClearCache_RemovesCachedImage() async throws {

        mockNetworking.mockData = try makeImageData()
        mockNetworking.mockResponse = makeResponse(
            statusCode: 200,
            mimeType: "image/png"
        )

        _ = await sut.loadImage(from: testURL)

        sut.clearCache()

        _ = await sut.loadImage(from: testURL)

        XCTAssertEqual(mockNetworking.requestCount, 2)
    }

    // MARK: - Helpers

    private var testURL: URL {
        URL(string: "https://example.com/image.png")!
    }

    private func makeResponse(
        statusCode: Int,
        mimeType: String
    ) -> HTTPURLResponse {

        HTTPURLResponse(
            url: testURL,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: [
                "Content-Type": mimeType
            ]
        )!
    }

//    private func makeImageData() throws -> Data {
//
//        let renderer = UIGraphicsImageRenderer(
//            size: CGSize(width: 10, height: 10)
//        )
//
//        let image = renderer.image { context in
//            UIColor.red.setFill()
//            context.fill(
//                CGRect(x: 0, y: 0, width: 10, height: 10)
//            )
//        }
//
//        guard let data = image.pngData() else {
//            throw NSError(
//                domain: "ImageLoaderTests",
//                code: 1
//            )
//        }
//
//        return data
//    }

    private func makeImageData() throws -> Data {

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 10, height: 10),
            format: format
        )

        let image = renderer.image { context in
            UIColor.red.setFill()
            context.fill(
                CGRect(x: 0, y: 0, width: 10, height: 10)
            )
        }

        guard let data = image.pngData() else {
            throw NSError(
                domain: "ImageLoaderTests",
                code: 1
            )
        }

        return data
    }
}
