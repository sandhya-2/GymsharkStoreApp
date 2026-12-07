//
//  NetworkManager.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

protocol Networkable {
    func get(url: URL) async throws -> Data
}

final class NetworkManager: Networkable {

    private let urlSession: Networking

    init(urlSession: Networking = URLSession.shared) {
        self.urlSession = urlSession
    }

    func get(url: URL) async throws -> Data {

        do {
            let (data, response) = try await urlSession.data(
                from: url,
                delegate: nil
            )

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

        } catch is CancellationError {
            throw CancellationError()

        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()

        } catch {
            throw APIError.networkError(error)
        }
    }
}
