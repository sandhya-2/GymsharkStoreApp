//
//  ProductCardView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//


import SwiftUI

struct ProductCardView: View {

    let product: Product

    private var productImage: String? {
        product.featuredMedia?.src ?? product.media.first?.src
    }

    var body: some View {

        HStack(spacing: 16) {

            ProductImageView(imageURL: productImage)
                .frame(width: 115, height: 145)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 8) {

                if let labels = product.labels,
                   !labels.isEmpty {

                    HStack(spacing: 5) {
                        ForEach(labels, id: \.self) { label in
                            ProductLabelView(label: label)
                        }
                    }
                }

                Text(product.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(product.colour)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(PriceFormatter.format(product.price))
                    .font(.subheadline.weight(.semibold))

                HStack(spacing: 5) {
                    Circle()
                        .fill(product.inStock ? .green : .red)
                        .frame(width: 7, height: 7)

                    Text(product.inStock ? "In Stock" : "Out of Stock")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

//#Preview {
//    ProductCardView()
//}
