//
//  ProductImageView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import SwiftUI

struct ProductImageView: View {

    let imageURL: String?
    var contentMode: ContentMode = .fill

    @State private var loadedImage: UIImage?
    @State private var isLoading = false
    @State private var hasFailed = false

    var body: some View {

        ZStack {

            placeholder

            if let loadedImage {
                Image(uiImage: loadedImage)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            }

            if isLoading {
                ProgressView()
            }
        }
        .clipped()
        .accessibilityHidden(true)
        .task(id: imageURL) {
            await loadImage()
        }
    }

    // MARK: - Load Image

    @MainActor
    private func loadImage() async {

        loadedImage = nil
        hasFailed = false

        guard let imageURL,
              let url = URL(string: imageURL),
              let scheme = url.scheme,
              ["https", "http"].contains(scheme.lowercased()),
              url.host != nil else {

            hasFailed = true
            return
        }

        isLoading = true

        defer {
            isLoading = false
        }

        let image = await ImageLoader.shared.loadImage(from: url)

        guard !Task.isCancelled else {
            return
        }

        withAnimation(.easeIn(duration: 0.15)) {
            if let image {
                loadedImage = image
            } else {
                hasFailed = true
            }
        }
    }

    // MARK: - Placeholder

    private var placeholder: some View {

        ZStack {

            Color(.systemGray6)

            Image(systemName: hasFailed ? "photo.badge.exclamationmark" : "photo")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
