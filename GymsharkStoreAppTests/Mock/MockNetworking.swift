//
//  MockNetworking.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 06/12/2026.
//

import Foundation

@testable import GymsharkStoreApp

final class MockNetworking: Networking {

    var mockData = Data()
    var mockResponse: URLResponse?
    var error: Error?
    var requestCount = 0

    func data(from url: URL, delegate: URLSessionTaskDelegate?) async throws
        -> (Data, URLResponse)
    {
        requestCount += 1
        
        if let error = error {
            throw error
        }

        guard let mockResponse = mockResponse else {
            throw APIError.invalidResponse
        }

        return (mockData, mockResponse)
    }
}
