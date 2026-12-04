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
    let size: String
    let inStock: Bool
    let inventoryQuantity: Int
    let price: Double

    var isAvailable: Bool {
        inStock && inventoryQuantity > 0
    }
}
