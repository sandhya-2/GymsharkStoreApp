//
//  MockAPIClient.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 04/12/2026.
//



import Foundation
@testable import GymsharkStoreApp

final class MockAPIClient: APIClientProtocol {

    var productsToReturn: [Product] = []

    var shouldThrowError = false

    private(set) var fetchProductsCallCount = 0

    func fetchProducts() async throws -> [Product] {

        fetchProductsCallCount += 1

        if shouldThrowError {
            throw URLError(.notConnectedToInternet)
        }

        return productsToReturn
    }
}
