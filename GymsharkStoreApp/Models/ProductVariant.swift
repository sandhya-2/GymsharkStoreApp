//
//  ProductVariant.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

struct ProductVariant: Codable, Identifiable, Hashable {
    let id: Int
    let sku: String
    var size: String
    var inStock: Bool
    var inventoryQuantity: Int
    let price: Double

    var isAvailable: Bool {
        inStock && inventoryQuantity > 0
    }
}
