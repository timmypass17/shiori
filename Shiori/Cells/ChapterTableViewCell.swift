//
//  ChapterTableViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/10/26.
//

import UIKit

class ChapterTableViewCell: UITableViewCell {

    static let reuseIdentifier = String(describing: ChapterTableViewCell.self)

    let unreadIndicator: UIView = {
        let view = UIView()
        view.backgroundColor = .tintColor
        view.layer.cornerRadius = 4
        view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            view.widthAnchor.constraint(equalToConstant: 8),
            view.heightAnchor.constraint(equalToConstant: 8)
        ])

        return view
    }()

    private let bookmarkImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "bookmark.fill"))
        return imageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.numberOfLines = 1
        return label
    }()

    private let uploadDateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .caption1)
        label.textColor = UIColor.label.withAlphaComponent(0.78)
        label.numberOfLines = 1
        return label
    }()

    // TODO: Add page
    private let lastPageReadLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    private let scanlatorLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .caption1)
        label.numberOfLines = 1
        label.textColor = UIColor.label.withAlphaComponent(0.78)
        return label
    }()

    let separatorLabel: UILabel = {
        let label = UILabel()
        label.text = "•"
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.label.withAlphaComponent(0.78)
        return label
    }()

    private let downloadButton: UIButton = {
        let button = UIButton()
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .regular)   // visual size
        button.setImage(UIImage(systemName: "arrow.down.circle", withConfiguration: config), for: .normal)
        button.tintColor = .label

        button.translatesAutoresizingMaskIntoConstraints = false
        // actual button frame and touch hitbox
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 44),
            button.heightAnchor.constraint(equalToConstant: 44)
        ])
        button.contentHorizontalAlignment = .trailing
        button.contentVerticalAlignment = .center
        return button
    }()

    private let titleContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.alignment = .center
        hstack.spacing = 6
        return hstack
    }()

    private let metadataContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 4
        return hstack
    }()

    private let contentContainer: UIStackView = {
        let vstack = UIStackView()
        vstack.axis = .vertical
        vstack.alignment = .leading
        vstack.spacing = 6
        return vstack
    }()

    private let container: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.alignment = .center
        hstack.translatesAutoresizingMaskIntoConstraints = false
        hstack.distribution = .fillProportionally
        return hstack
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear

        titleContainer.addArrangedSubview(bookmarkImageView)
        titleContainer.addArrangedSubview(unreadIndicator)
        titleContainer.addArrangedSubview(nameLabel)

        metadataContainer.addArrangedSubview(uploadDateLabel)
        metadataContainer.addArrangedSubview(separatorLabel)
        metadataContainer.addArrangedSubview(scanlatorLabel)

        contentContainer.addArrangedSubview(titleContainer)
        contentContainer.addArrangedSubview(metadataContainer)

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


    func update(chapter: ChapterType) {
        nameLabel.text = chapter.name
        uploadDateLabel.text = nil

        if let timestamp = TimeInterval(chapter.uploadDate) {
            let uploadDate = Date(timeIntervalSince1970: timestamp / 1000) // convert ms to s
            uploadDateLabel.text = uploadDate.formatted(date: .abbreviated, time: .omitted)
        }

        unreadIndicator.isHidden = chapter.isRead
        bookmarkImageView.isHidden = !chapter.isBookmarked
        downloadButton.isHidden = chapter.isDownloaded

        scanlatorLabel.text = chapter.scanlator

        if chapter.isRead {
            nameLabel.textColor = .label.withAlphaComponent(0.38)
        } else {
            nameLabel.textColor = .label
        }
    }
}
