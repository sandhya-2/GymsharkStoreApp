//
//  ImageLoader.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation
import UIKit

@MainActor
final class ImageLoader {

    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }

    // MARK: - Load Image

    func loadImage(from url: URL) async -> UIImage? {

        let cacheKey = url as NSURL

        // Check cache
        if let cachedImage = cache.object(forKey: cacheKey) {
            print("IMAGE CACHE HIT:", url.lastPathComponent)
            return cachedImage
        }

        do {
            print("DOWNLOADING:", url.absoluteString)

            let (data, response) = try await session.data(from: url)

            // Check HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                print("INVALID HTTP RESPONSE:", response)
                return nil
            }

            print("HTTP STATUS:", httpResponse.statusCode)

            guard (200...299).contains(httpResponse.statusCode) else {
                print("HTTP ERROR:", httpResponse.statusCode)
                return nil
            }

            // Decode image
            guard let image = UIImage(data: data) else {
                print("IMAGE DECODING FAILED:", url)
                return nil
            }

            // Cache image
            cache.setObject(
                image,
                forKey: cacheKey,
                cost: data.count
            )

            print("IMAGE LOADED:", url.lastPathComponent)

            return image

        } catch {
            print("IMAGE DOWNLOAD FAILED:", error.localizedDescription)
            return nil
        }
    }


    // MARK: - Clear Cache

    func clearCache() {
        cache.removeAllObjects()
    }
}
