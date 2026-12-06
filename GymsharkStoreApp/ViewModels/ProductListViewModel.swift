//
//  ProductListViewModel.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//


import Foundation
import Combine

@MainActor
final class ProductListViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var searchText = ""

    // MARK: - Dependencies

    private let repository: ProductRepositoryProtocol

    // MARK: - Initializer

    init(repository: ProductRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Filtered Products

    var filteredProducts: [Product] {
        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !query.isEmpty else {
            return products
        }

        return products.filter { product in
            product.title.localizedCaseInsensitiveContains(query)
            || product.colour.localizedCaseInsensitiveContains(query)
        }
    }

    // MARK: - Load Products

    /* load products if needed */
    func loadProducts() async {
        guard products.isEmpty else { return }
            await refreshProducts()
    }
    
    func refreshProducts() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        do {
            products = try await repository.fetchProducts()
            
        } catch is CancellationError {
            // Task cancelled, not a user-facing error
        } catch let error as URLError where error.code == .cancelled {
            // URLSession cancellation, same
        } catch {
            errorMessage = error.localizedDescription
        }        

    }

    // MARK: - Clear Search

    func clearSearch() {
        searchText = ""
    }
}


