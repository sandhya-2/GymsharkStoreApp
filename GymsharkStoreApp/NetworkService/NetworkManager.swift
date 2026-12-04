//
//  NetworkManager.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

struct NetworkManager: Networkable {

    private let urlSession: URLSession

    init(urlSession: URLSession = .shared) {
        self.urlSession = urlSession
    }

    func get(url: URL) async throws -> Data {

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30

        do {
            let (data, response) = try await urlSession.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.httpError(
                    statusCode: httpResponse.statusCode
                )
            }

            return data

        } catch let error as APIError {
            throw error

        } catch {
            throw APIError.networkError(error)
        }
    }
}
