//
//  MockNetworkManager.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 06/12/2026.
//

import Foundation
@testable import GymsharkStoreApp

final class MockNetworkManager: Networkable {

    var errorToThrow: Error?
    var dataToReturn: Data?

    private(set) var getCallCount = 0
    private(set) var lastRequestedURL: URL?

    func get(url: URL) async throws -> Data {
        getCallCount += 1
        lastRequestedURL = url

        if let errorToThrow {
            throw errorToThrow
        }

        if let dataToReturn {
            return dataToReturn
        }

        let bundle = Bundle(for: MockNetworkManager.self)

        guard let fileURL = bundle.url(
            forResource: "ProductSample",
            withExtension: "json"
        ) else {
            throw APIError.networkError(URLError(.fileDoesNotExist))
        }

        do {
            return try Data(contentsOf: fileURL)
        } catch {
            throw APIError.networkError(error)
        }
    }
}
