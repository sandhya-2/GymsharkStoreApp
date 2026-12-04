//
//  ProductMedia.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

// MARK: - Media
struct ProductMedia: Codable, Identifiable, Hashable {
    let id: Int
    let productId: Int
    let position: Int
    let alt: String?
    let width: Int
    let height: Int
    let src: String
    let variantIds: [Int]
    let createdAt: Date
    let updatedAt: Date
    let adminGraphqlApiId: String

    enum CodingKeys: String, CodingKey {
        case id, position, alt, width, height, src
        case productId = "product_id"
        case variantIds = "variant_ids"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case adminGraphqlApiId = "admin_graphql_api_id"
    }
}
