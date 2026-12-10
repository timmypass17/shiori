//
//  ExtensionTableViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/8/26.
//

import UIKit

class ExtensionTableViewCell: UITableViewCell {

    // class var: similar to static except it allows subclasses to override
    class var reuseIdentifier: String {
        String(describing: ExtensionTableViewCell.self)
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    private let iconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        // .required hugging keeps the icon and button at their intrinsic widths.
        // .defaultLow hugging lets contentStack expand to fill the remaining horizontal space.
        imageView.setContentHuggingPriority(.required, for: .horizontal)
        return imageView
    }()

    private let contentStack: UIStackView = {
        let vstack = UIStackView()
        vstack.axis = .vertical
        return vstack
    }()

    // There is no "protected" access modifier. Can use fileprivate but the code has to be in the same file. Just leave as internal.
    let container: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 8
        hstack.translatesAutoresizingMaskIntoConstraints = false
        return hstack
    }()

    private var imageTask: Task<Void, Never>?
    private var representedURL: URL?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        accessoryType = .disclosureIndicator

        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(descriptionLabel)

        container.addArrangedSubview(iconView)
        container.addArrangedSubview(contentStack)

        contentView.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            container.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),

            iconView.widthAnchor.constraint(equalToConstant: 42),
            iconView.heightAnchor.constraint(equalToConstant: 42),
        ])

    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // if the cell is reusable (has a reuse identifier), this is called just before the cell is returned from the table view method dequeueReusableCellWithIdentifier:
    override func prepareForReuse() {
        super.prepareForReuse()

        imageTask?.cancel()
        imageTask = nil

        representedURL = nil
        iconView.image = UIImage(systemName: "book.closed")
    }

    func update(title: String, description: String, imageURL: URL?) {
        imageTask?.cancel()
        representedURL = imageURL
        iconView.image = UIImage(systemName: "book.closed")

        titleLabel.text = title
        descriptionLabel.text = description

        guard let url = imageURL else {
            return
        }

        imageTask = Task { [weak self] in
            do {
                let image = try await ImageCache.shared.image(for: url)

                guard !Task.isCancelled,
                      let self,
                      self.representedURL == url else {
                    return
                }

                self.iconView.image = image
            } catch {
                guard !Task.isCancelled else {
                    return
                }

                print("Failed to load thumbnail: \(error)")
            }
        }
    }
}
