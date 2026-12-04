//
//  ProductDetailView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import SwiftUI

struct ProductDetailView: View {

    let product: Product

    @State private var selectedSize: ProductVariant?

    private var productImages: [ProductMedia] {
        product.media.sorted {
            $0.position < $1.position
        }
    }

    private var availableSizes: [ProductVariant] {
        product.availableSizes.filter {
            $0.isAvailable
        }
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // MARK: - Product Images

                imageCarousel

                // MARK: - Product Information

                VStack(alignment: .leading, spacing: 12) {

                    if let labels = product.labels,
                        !labels.isEmpty
                    {

                        HStack {
                            ForEach(labels, id: \.self) { label in
                                ProductLabelView(label: label)
                            }
                        }
                    }

                    Text(product.title)
                        .font(.title2.weight(.bold))

                    Text(product.colour)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 10) {

                        Text(PriceFormatter.format(product.price))
                            .font(.title3.weight(.semibold))

                        if let comparePrice = product.compareAtPrice {
                            Text(PriceFormatter.format(comparePrice))
                                .font(.subheadline)
                                .strikethrough()
                                .foregroundStyle(.secondary)
                        }
                    }

                    stockStatus
                }
                .padding(.horizontal)

                Divider()

                // MARK: - Size Selection

                sizeSelection

                Divider()

                // MARK: - Description

                VStack(alignment: .leading, spacing: 12) {

                    Text("Product Description")
                        .font(.headline)

                    HTMLDescriptionView(html: product.description)
                        .frame(minHeight: 40)
                }
                .padding(.horizontal)

            }
            .padding(.bottom, 30)
        }
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Image Carousel

    private var imageCarousel: some View {

        TabView {

            ForEach(productImages) { media in

                ProductImageView(imageURL: media.src)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fit)
                    .clipped()
            }

            if productImages.isEmpty {
                ProductImageView(imageURL: nil)
                    .aspectRatio(1, contentMode: .fit)
            }
        }
        .tabViewStyle(.page)
        .frame(height: 380)
    }

    // MARK: - Stock Status

    private var stockStatus: some View {

        HStack(spacing: 6) {

            Circle()
                .fill(product.inStock ? .green : .red)
                .frame(width: 8, height: 8)

            Text(product.inStock ? "In Stock" : "Out of Stock")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Size Selection

    private var sizeSelection: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Select Size")
                .font(.headline)

            if availableSizes.isEmpty {

                Text("No sizes currently available")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

            } else {

                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 65), spacing: 10)
                    ],
                    spacing: 10
                ) {

                    ForEach(product.availableSizes) { variant in

                        Button {
                            guard variant.isAvailable else { return }
                            selectedSize = variant
                        } label: {

                            Text(variant.size.uppercased())
                                .font(.subheadline.weight(.medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    selectedSize?.id == variant.id
                                        ? Color.black
                                        : Color(.systemGray6)
                                )
                                .foregroundStyle(
                                    selectedSize?.id == variant.id
                                        ? Color.white
                                        : Color.primary
                                )
                                .overlay {
                                    if !variant.isAvailable {
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(
                                                Color.gray.opacity(0.5),
                                                lineWidth: 1
                                            )
                                    }
                                }
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 6)
                                )
                                .opacity(variant.isAvailable ? 1 : 0.4)
                        }
                        .disabled(!variant.isAvailable)
                    }
                }
            }

            if let selectedSize {
                Text("Selected size: \(selectedSize.size.uppercased())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
    }
}

//#Preview {
//    ProductDetailView()
//}
