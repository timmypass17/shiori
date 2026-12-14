//
//  ChapterSelectorButton.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/12/26.
//

import UIKit

final class ChapterSelectorButton: UIButton {

    private let glassView: UIVisualEffectView = {
        let view = UIVisualEffectView()
        view.translatesAutoresizingMaskIntoConstraints = false
        // Let the UIButton handle taps and menu presentation.
        view.isUserInteractionEnabled = false
        return view
    }()

    let chapterNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Chapter 1"
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .label
        label.numberOfLines = 1
        return label
    }()

    let scanlatorLabel: UILabel = {
        let label = UILabel()
        label.text = "Official"
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()

    private let textStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let chevronImageView: UIImageView = {
        let config = UIImage.SymbolConfiguration(
            pointSize: 12,
            weight: .semibold
        )

        let imageView = UIImageView(
            image: UIImage(systemName: "chevron.down", withConfiguration: config)
        )

        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit

        imageView.translatesAutoresizingMaskIntoConstraints = false
//        imageView.setContentHuggingPriority(.required, for: .horizontal)
//        imageView.setContentCompressionResistancePriority(.required, for: .horizontal)

        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        textStack.addArrangedSubview(chapterNameLabel)
        textStack.addArrangedSubview(scanlatorLabel)

        glassView.contentView.addSubview(textStack) // contentView usually exists for container uiviews

        addSubview(glassView)
        addSubview(chevronImageView)

        NSLayoutConstraint.activate([
            textStack.leadingAnchor.constraint(equalTo: glassView.contentView.layoutMarginsGuide.leadingAnchor, constant: 32),
            textStack.trailingAnchor.constraint(equalTo: glassView.contentView.layoutMarginsGuide.trailingAnchor, constant: -32),
            textStack.topAnchor.constraint(equalTo: glassView.contentView.layoutMarginsGuide.topAnchor),
            textStack.bottomAnchor.constraint(equalTo: glassView.contentView.layoutMarginsGuide.bottomAnchor),

            glassView.leadingAnchor.constraint(equalTo: leadingAnchor),
            glassView.trailingAnchor.constraint(equalTo: trailingAnchor),
            glassView.topAnchor.constraint(equalTo: topAnchor),
            glassView.bottomAnchor.constraint(equalTo: bottomAnchor),

            chevronImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            chevronImageView.topAnchor.constraint(equalTo: topAnchor),
            chevronImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

//        setContentCompressionResistancePriority(.required, for: .horizontal)

        setupAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

//    override var intrinsicContentSize: CGSize {
//        let size = textStack.systemLayoutSizeFitting(
//            UIView.layoutFittingCompressedSize
//        )
//
//        return CGSize(
//            width: size.width + 16,
//            height: size.height + 8
//        )
//    }

    private func setupAppearance() {
        if #available(iOS 26.0, *) {
            let glassEffect = UIGlassEffect()
            glassEffect.isInteractive = true
            glassView.effect = glassEffect
            glassView.cornerConfiguration = .capsule()
        } else {
            glassView.effect = UIBlurEffect(style: .systemMaterial)
            glassView.layer.cornerRadius = 12
            glassView.clipsToBounds = true
        }
    }

    func update(chapter: ChapterType) {
        chapterNameLabel.text = chapter.name
        scanlatorLabel.text = chapter.scanlator ?? "-"

        guard let menu else { return }

        let updatedChildren = menu.children.map { element -> UIMenuElement in
            guard let action = element as? UIAction else { return element }
            action.state = (action.identifier.rawValue == "\(chapter.id)") ? .on : .off
            return action
        }

        self.menu = menu.replacingChildren(updatedChildren)
    }

}
