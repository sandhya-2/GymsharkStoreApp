//
//  APIError.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

// MARK: - API Errors

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case networkError(Error)
    case decodingError(Error)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The API URL is invalid."

        case .invalidResponse:
            return "The server returned an invalid response."

        case .httpError(let statusCode):
            return "Server error. HTTP status code: \(statusCode)."
            
        case .networkError(let error):
                    return "Network error: \(error.localizedDescription)"

        case .decodingError(let error):
            return "Unable to decode products: \(error.localizedDescription)"

        case .emptyResponse:
            return "No products were returned."
        }
    }
}
