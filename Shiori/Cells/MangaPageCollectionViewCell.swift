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
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let spinnerIndicator: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        return spinner
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(imageView)
        contentView.addSubview(spinnerIndicator)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            spinnerIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            spinnerIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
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
        spinnerIndicator.stopAnimating()
    }

    func update(url: URL?) {
        imageTask?.cancel()

        representedURL = url
        imageView.image = nil

        guard let url else { return }

        imageTask = Task { [weak self] in
            guard let self else { return }
            do {
                spinnerIndicator.startAnimating()
                defer { spinnerIndicator.stopAnimating() }

                let image = try await ImageCache.shared.image(for: url)

                guard !Task.isCancelled,
                      representedURL == url else {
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
