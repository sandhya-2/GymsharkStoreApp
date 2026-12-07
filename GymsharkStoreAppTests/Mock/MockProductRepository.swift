//
//  MockProductRepository.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

@testable import GymsharkStoreApp

final class MockProductRepository: ProductRepositoryProtocol {

    var productsToReturn: [Product] = []

    var shouldThrowError = false
    var errorToThrow: Error?
    var delayNanoseconds: UInt64 = 0

    private(set) var fetchProductsCallCount = 0

    func fetchProducts() async throws -> [Product] {

        fetchProductsCallCount += 1

        if let errorToThrow {
            throw errorToThrow
        }

        if shouldThrowError {
            throw URLError(.notConnectedToInternet)
        }

        if delayNanoseconds > 0 {
            try await Task.sleep(
                nanoseconds: delayNanoseconds
            )
        }

        return productsToReturn
    }
}
