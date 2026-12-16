//
//  MangaCollectionViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

class MangaCollectionViewCell: UICollectionViewCell {

    let coverImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true  // prevents image overflow
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .secondarySystemFill
        return imageView
    }()

    let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.numberOfLines = 2
        return label
    }()

    private var imageTask: Task<Void, Never>?
    private var representedURL: URL?

    override func prepareForReuse() {
        super.prepareForReuse()

        imageTask?.cancel()
        imageTask = nil

        representedURL = nil
//        coverImageView.image = UIImage(systemName: "book.closed")
    }

    func update(title: String, imageURL: URL?) {
        titleLabel.text = title
//        coverImageView.image = UIImage(systemName: "book.closed")

        imageTask?.cancel()
        representedURL = imageURL

        guard let url = imageURL else {
            return
        }

        imageTask = Task { [weak self] in
            do {
                let image = try await ImageCache.shared.image(for: url)

                guard !Task.isCancelled,
                      let self,
                      self.representedURL == url else {
                    return
                }

                self.coverImageView.image = image
            } catch {
                guard !Task.isCancelled else {
                    return
                }

                print("Failed to load thumbnail: \(error)")
            }
        }
    }
}
