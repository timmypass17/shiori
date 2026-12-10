//
//  AvailableExtensionTableViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

class AvailableExtensionTableViewCell: ExtensionTableViewCell {

    let installButton: UIButton = {
        let button = UIButton()
        button.setTitle("Install", for: .normal)
        button.setContentHuggingPriority(.required, for: .horizontal)
        return button
    }()

    override class var reuseIdentifier: String {
        String(describing: AvailableExtensionTableViewCell.self)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        container.addArrangedSubview(installButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
