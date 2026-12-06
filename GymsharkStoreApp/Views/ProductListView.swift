//
//  ProductListView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import SwiftUI

struct ProductListView: View {

    @StateObject private var viewModel: ProductListViewModel

    init(
        repository: ProductRepositoryProtocol = ProductRepository()
    ) {
        _viewModel = StateObject(
            wrappedValue: ProductListViewModel(
                repository: repository
            )
        )
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            contentView
                .navigationTitle("Gymshark")
                .searchable(
                    text: $viewModel.searchText,
                    prompt: "Search products or colours"
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text(
                            "^[\(viewModel.filteredProducts.count) product](inflect: true)"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
                .task {
                    await viewModel.loadProducts()
                }
                .alert(
                    "Something went wrong",
                    isPresented: errorAlertBinding
                ) {
                    Button("Retry") {
                        Task {
                            await viewModel.refreshProducts()
                        }
                    }

                    Button("OK", role: .cancel) {
                        viewModel.errorMessage = nil
                    }
                } message: {
                    Text(viewModel.errorMessage ?? "Please try again.")
                }
        }
    }

    // MARK: - Content View

    @ViewBuilder
    private var contentView: some View {

        if viewModel.isLoading && viewModel.products.isEmpty {

            ProgressView("Loading products...")

        } else if viewModel.products.isEmpty {

            emptyState

        } else if viewModel.filteredProducts.isEmpty {

            ContentUnavailableView.search(
                text: viewModel.searchText
            )

        } else {

            productList
        }
    }

    // MARK: - Error Alert Binding

    private var errorAlertBinding: Binding<Bool> {

        Binding(
            get: {
                viewModel.errorMessage != nil
            },
            set: { isPresented in
                if !isPresented {
                    viewModel.errorMessage = nil
                }
            }
        )
    }

    // MARK: - Product List

    private var productList: some View {

        List(viewModel.filteredProducts) { product in

            NavigationLink {
                ProductDetailView(product: product)
            } label: {
                ProductCardView(product: product)
            }
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refreshProducts()
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {

        ContentUnavailableView {
            Label("No Products Available", systemImage: "bag")
        } description: {
            Text("There are currently no products to display.")
        } actions: {
            Button("Try Again") {
                Task { await viewModel.refreshProducts() }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ProductListView()
}
