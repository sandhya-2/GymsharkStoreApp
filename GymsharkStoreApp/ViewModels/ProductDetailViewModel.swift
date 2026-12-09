//
//  ProductDetailViewModel.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Combine
import Foundation

final class ProductDetailViewModel: ObservableObject {

    // MARK: - Product

    let product: Product

    // MARK: - Published Properties

    @Published private(set) var selectedSize: ProductVariant?
    
    // MARK: - Images

    let productImages: [ProductMedia]

    // MARK: - Initializer

    init(product: Product) {
        self.product = product
        self.productImages = product.media.sorted { $0.position < $1.position }
    }

    // MARK: - Product Information

    var productTitle: String {
        product.title
    }

    var productColour: String {
        product.colour
    }

    var productPrice: String {
        PriceFormatter.format(product.price)
    }

    var productDescription: String {
        product.description
    }

    // MARK: - Labels

    var productLabels: [String] {
        product.labels ?? []
    }

    // MARK: - Sizes

    var availableSizes: [ProductVariant] {
        product.availableSizes
    }

    var inStockSizes: [ProductVariant] {
        product.availableSizes.filter { $0.isAvailable }
    }

    // MARK: - Stock

    var isInStock: Bool {
        product.inStock
    }

    // MARK: - Size Selection

    func selectSize(_ variant: ProductVariant) {
        guard variant.isAvailable else { return }
        selectedSize = variant
    }

    func clearSelectedSize() {
        selectedSize = nil
    }

    var hasSelectedSize: Bool {
        selectedSize != nil
    }
}
