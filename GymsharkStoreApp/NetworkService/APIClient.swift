//
//  APIClient.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

// MARK: - API Client

struct APIClient: APIClientProtocol {

    private let networkManager: Networkable

    private let endpoint = APIConfiguration.productsEndpoint

    init(networkManager: Networkable = NetworkManager()) {
            self.networkManager = networkManager
        }

    // MARK: - Fetch Products

    func fetchProducts() async throws -> [Product] {

        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }

        let data = try await networkManager.get(url: url)

        guard !data.isEmpty else {
            throw APIError.emptyResponse
        }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            let response = try decoder.decode(ProductResponse.self, from: data)

            return response.hits
            
        } catch {
         
            throw APIError.decodingError(error)
            
        }         
    }
}
