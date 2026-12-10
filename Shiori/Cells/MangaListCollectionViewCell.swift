//
//  MangaListCollectionViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

class MangaListCollectionViewCell: MangaCollectionViewCell {

    private let container: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.translatesAutoresizingMaskIntoConstraints = false
        return hstack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        container.addArrangedSubview(coverImageView)
        container.addArrangedSubview(titleLabel)

        contentView.addSubview(container)
        
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: contentView.topAnchor),
            container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            coverImageView.widthAnchor.constraint(equalToConstant: 42),
            coverImageView.heightAnchor.constraint(equalTo: coverImageView.widthAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
