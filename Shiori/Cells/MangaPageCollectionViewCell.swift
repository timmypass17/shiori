//
//  MangaPageCollectionViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/11/26.
//

import UIKit

class MangaPageCollectionViewCell: UICollectionViewCell {

    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private var imageTask: Task<Void, Never>?
    private var representedURL: URL?

    override func prepareForReuse() {
        super.prepareForReuse()

        imageTask?.cancel()
        imageTask = nil
        representedURL = nil
        imageView.image = nil
    }

    func update(url: URL?) {
        imageTask?.cancel()

        representedURL = url
        imageView.image = nil

        guard let url else { return }

        imageTask = Task { [weak self] in
            do {
                let image = try await ImageCache.shared.image(for: url)

                guard !Task.isCancelled,
                      let self,
                      self.representedURL == url else {
                    return
                }

                self.imageView.image = image
            } catch {
                guard !Task.isCancelled else { return }
                print("Failed to load page: \(error)")
            }
        }
    }
}
