//
//  LoadingCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/22/26.
//

import UIKit

class LoadingCell: UICollectionViewCell {
    private let spinner = UIActivityIndicatorView(style: .medium)

    override init(frame: CGRect) {
        super.init(frame: frame)
        spinner.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(spinner)

        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func startAnimating() {
        spinner.startAnimating()
    }
}
