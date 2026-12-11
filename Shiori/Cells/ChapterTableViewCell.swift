//
//  ChapterTableViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/10/26.
//

import UIKit

class ChapterTableViewCell: UITableViewCell {

    static let reuseIdentifier = String(describing: ChapterTableViewCell.self)

    // TODO: Add book mark image
    private let nameLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    private let uploadDateLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    // TODO: Add page
    private let lastPageReadLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    private let scanlatorLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    private let downloadButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: "arrow.down.circle"), for: .normal)
        return button
    }()

    private let secondaryContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        return hstack
    }()

    private let contentContainer: UIStackView = {
        let vstack = UIStackView()
        vstack.axis = .vertical
        return vstack
    }()

    private let container: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.translatesAutoresizingMaskIntoConstraints = false
        return hstack
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear

        secondaryContainer.addArrangedSubview(uploadDateLabel)
        secondaryContainer.addArrangedSubview(scanlatorLabel)

        contentContainer.addArrangedSubview(nameLabel)
        contentContainer.addArrangedSubview(secondaryContainer)

        container.addArrangedSubview(contentContainer)
        container.addArrangedSubview(downloadButton)

        contentView.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            container.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(name: String, uploadDate: Date, scanlator: String?) {
        nameLabel.text = name
        uploadDateLabel.text = uploadDate.formatted(date: .abbreviated, time: .omitted)
        scanlatorLabel.text = scanlator
    }
}
