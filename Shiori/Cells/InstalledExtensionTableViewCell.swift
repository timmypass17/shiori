//
//  InstalledExtensionTableViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

class InstalledExtensionTableViewCell: ExtensionTableViewCell {
    override class var reuseIdentifier: String {
        String(describing: InstalledExtensionTableViewCell.self)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        accessoryType = .disclosureIndicator
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
