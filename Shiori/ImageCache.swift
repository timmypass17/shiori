//
//  ImageCache.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

// inFlightTasks isn't thread safe, use actor to ensure only only 1 task can acess this class at a time
class ImageCache {

    static let shared = ImageCache()
    private let lock = NSLock() // ensure only 1 thead access shared variables at a time to prevent race conditions

    private init() {}

    //    private let cache = NSCache<NSURL, UIImage>()

    private let cache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.totalCostLimit = 100 * 1024 * 1024 // 100 MB limit
        return cache
    }()

    private struct InFlightRequest {
        let id: UUID
        let task: Task<UIImage, Error>
    }

    // Possible to have multiple requests to same url (e.g. prefetching images at same time as regular image loading)
    // Prevents multiple callers from downloading the same URL unnecessarily.
    private var inFlightTasks: [URL: InFlightRequest] = [:]

    private enum LookupResult {
        case cached(UIImage)
        case task(InFlightRequest)
    }

    func image(for url: URL) async throws -> UIImage {
        let result = lock.withLock {
            // Cache hit
            if let cachedImage = cache.object(forKey: url as NSURL) {
//                print("Timmy cache hit: \(url)")
                return LookupResult.cached(cachedImage)
            }

            // Request for this url already pending
            if let existingRequest = inFlightTasks[url] {
//                print("Timmy existing request: \(url)")
                return LookupResult.task(existingRequest)
            }

            // Create new request for image
//            print("Timmy new: \(url)")
            let task = Task<UIImage, Error> {
                let (data, response) = try await URLSession.shared.data(from: url)

                guard let httpResponse = response as? HTTPURLResponse,
                      (200..<300).contains(httpResponse.statusCode) else {
                    throw URLError(.badServerResponse)
                }

                // .byPreparingForDisplay() decodes an image in the background instead of main thread
                guard let sourceImage = UIImage(data: data),
                      let image = await sourceImage.byPreparingForDisplay() else {
                    throw URLError(.cannotDecodeContentData)
                }

                return image
            }

            let request = InFlightRequest(
                id: UUID(),
                task: task
            )

            inFlightTasks[url] = request

            return LookupResult.task(request)
        }

        // Return cached image immediately.
        if case .cached(let image) = result {
            return image
        }

        guard case .task(let request) = result else {
            fatalError("Unexpected lookup result")
        }

        // Await the shared task WITHOUT holding the lock.
        do {
            let image = try await request.task.value

            // Cache the result and remove the completed request.
            let cost = image.cgImage.map { $0.bytesPerRow * $0.height } ?? 0

            lock.withLock {
                cache.setObject(image, forKey: url as NSURL, cost: cost)

                // Checks whether the request currently stored in inFlightTasks is the same request that the current function originally started or joined. So any tasks that is waiting for that url can cancel it, if it hasn't already.
                // Function A creates Request A with UUID 123.
                // Function B finds and awaits Request A, also holding UUID 123.
                // Function C starts Request B later with UUID 456.
                // When Function A or B finishes, either can clean up Request A because both hold UUID 123.
                // But neither can accidentally remove Request B (456).
                if inFlightTasks[url]?.id == request.id {
                    inFlightTasks[url] = nil
                }
            }

            return image

        } catch {
            // Remove failed requests so future calls can retry.
            lock.withLock {
                if inFlightTasks[url]?.id == request.id {
                    inFlightTasks[url] = nil
                }
            }

            throw error
        }
    }

    func images(for urls: [URL]) async throws -> [UIImage] {
        try await withThrowingTaskGroup(of: (Int, UIImage).self) { group in
            for (index, url) in urls.enumerated() {
                group.addTask {
                    let image = try await self.image(for: url)
                    return (index, image)
                }
            }

            var results = Array<UIImage?>(repeating: nil, count: urls.count)

            // Preserve image order because they get processed in any order
            for try await (index, image) in group {
                results[index] = image
            }

            return results.compactMap { $0 }
        }
    }
}
