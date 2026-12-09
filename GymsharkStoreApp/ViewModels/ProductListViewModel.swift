//
//  ProductListViewModel.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Combine
import Foundation

@MainActor
final class ProductListViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published private(set) var products: [Product] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""

    // MARK: - Dependencies

    private let repository: ProductRepositoryProtocol

    // MARK: - Private Properties

    private var hasLoaded = false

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

    /// Loads products once. Subsequent calls are ignored after a successful load.
    func loadProducts() async {
        guard !hasLoaded else { return }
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
            hasLoaded = true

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
