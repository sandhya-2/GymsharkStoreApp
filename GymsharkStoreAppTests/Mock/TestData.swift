//
//  StubProductRepository.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 06/12/2026.
//

import XCTest
@testable import GymsharkStoreApp

@MainActor
enum TestData {

    static func products() throws -> [Product] {
        let bundle = Bundle(for: ProductListViewModelTests.self)

        let url = try XCTUnwrap(
            bundle.url(forResource: "ProductSample", withExtension: "json")
        )

        let data = try Data(contentsOf: url)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder
            .decode(ProductResponse.self, from: data)
            .hits
    }
}
