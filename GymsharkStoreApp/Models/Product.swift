//
//  Product.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

struct Product: Codable, Identifiable, Hashable {
    let id: Int
    let objectID: String
    let sku: String
    let handle: String
    let title: String
    let description: String
    let type: String
    let gender: [String]
    let fit: String?
    var labels: [String]?
    let colour: String
    let price: Double
    let compareAtPrice: Double?
    let discountPercentage: Double?
    var inStock: Bool
    var sizeInStock: [String]?
    var availableSizes: [ProductVariant]
    let featuredMedia: ProductMedia?
    let media: [ProductMedia]
}
