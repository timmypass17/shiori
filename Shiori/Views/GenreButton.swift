//
//  GenreButton.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/10/26.
//

import UIKit

class GenreButton: UIButton {

    init(title: String) {
        super.init(frame: .zero)

        var config: UIButton.Configuration

        if #available(iOS 26.0, *) {
            config = UIButton.Configuration.glass()
        } else {
            config = UIButton.Configuration.plain()
        }
        config.title = title

        config.baseForegroundColor = .label
        config.titleTextAttributesTransformer =
            UIConfigurationTextAttributesTransformer { attributes in
                var attributes = attributes
                attributes.font = .systemFont(ofSize: 12, weight: .regular)
                return attributes
            }

        config.background.backgroundColor = .clear
//        config.background.strokeColor = UIColor.tintColor.withAlphaComponent(0.35)
//        config.background.strokeColor = .secondaryLabel
//        config.background.strokeWidth = 1.0
//        config.background.cornerRadius = 8
        config.cornerStyle = .small

        config.contentInsets = NSDirectionalEdgeInsets(
            top: 0,
            leading: 8,
            bottom: 0,
            trailing: 8
        )

        configuration = config
        heightAnchor.constraint(greaterThanOrEqualToConstant: 32).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
