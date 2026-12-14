//
//  MangaPageCollectionViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/11/26.
//

import UIKit

class MangaPageCollectionViewCell: UICollectionViewCell {

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 4.0
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    private let spinnerIndicator: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        return spinner
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        scrollView.delegate = self

        contentView.addSubview(scrollView)
        scrollView.addSubview(imageView)

        contentView.addSubview(spinnerIndicator)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: contentView.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            imageView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),

            imageView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            imageView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor),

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
        scrollView.setZoomScale(1.0, animated: false)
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

    func resetZoom() {
        scrollView.setZoomScale(1.0, animated: false)
    }
}

extension MangaPageCollectionViewCell: UIScrollViewDelegate {
    // Tell scrollview which subview should scale when user pinches
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }


}
