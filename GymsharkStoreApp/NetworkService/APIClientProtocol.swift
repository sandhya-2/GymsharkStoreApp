//
//  APIClientProtocol.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

// MARK: - API Client Protocol

protocol APIClientProtocol {
    func fetchProducts() async throws -> [Product]
}
