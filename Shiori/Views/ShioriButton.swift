//
//  ShioriButton.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/14/26.
//

import UIKit

class ShioriButton: UIButton {

    init() {
        super.init(frame: .zero)

        var config: UIButton.Configuration
        if #available(iOS 26.0, *) {
            config = UIButton.Configuration.glass()
        } else {
            // Fallback on earlier versions
            config = UIButton.Configuration.plain()
        }
        config.cornerStyle = .medium

        config.imagePadding = 8
        config.baseBackgroundColor = .clear
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 12)

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 14)
        config.preferredSymbolConfigurationForImage = symbolConfig

        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
            return outgoing
        }

        contentHorizontalAlignment = .leading
        configuration = config
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

}
