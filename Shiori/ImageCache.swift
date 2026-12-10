//
//  ImageCache.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

final class ImageCache {

    static let shared = ImageCache()

    private init() {}

    private let cache = NSCache<NSURL, UIImage>()

    func image(for url: URL) async throws -> UIImage {

        // Return cached image if available
        if let cachedImage = cache.object(forKey: url as NSURL) {
            return cachedImage
        }

        // Download image
        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        guard let image = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }

        // Store image in cache
        cache.setObject(image, forKey: url as NSURL)

        return image
    }
}
