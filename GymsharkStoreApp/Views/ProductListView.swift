
//
//  ProductListView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import SwiftUI

struct ProductListView: View {

    @StateObject private var viewModel: ProductListViewModel

    init(repository: ProductRepository = ProductRepository(
        apiClient: APIClient()
    )) {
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
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text("\(viewModel.products.count) products")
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
                            await viewModel.loadProducts()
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

        List(viewModel.products) { product in

            NavigationLink {
                ProductDetailView(product: product)
            } label: {
                ProductCardView(product: product)
            }
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.loadProducts()
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {

        ContentUnavailableView(
            "No Products Available",
            systemImage: "bag",
            description: Text(
                "There are currently no products to display."
            )
        )
    }
}

// MARK: - Preview

#Preview {
    ProductListView()
}
