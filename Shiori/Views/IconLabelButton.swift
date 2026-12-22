//
//  IconLabelButton.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/10/26.
//

import UIKit

class IconLabelButton: UIButton {

    let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = UIColor.label.withAlphaComponent(0.38)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 20),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor)
        ])
        return imageView
    }()

    let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = UIColor.label.withAlphaComponent(0.38)
        return label
    }()

    let container: UIStackView = {
        let vstack = UIStackView()
        vstack.axis = .vertical
        // default is fill, which tries to make every arranged subview fill the stack view's width, making the image large
        vstack.alignment = .center
        vstack.spacing = 4
        // UIStackView.isUserInteractionEnabled defaults to true, it can become the hit-tested view instead of the button.
        // When set to false, the view ignores touch events and removes itself from hit-testing. Any touches on that view pass straight through to whatever view is underneath it in the view hierarchy.
        vstack.isUserInteractionEnabled = false
        vstack.translatesAutoresizingMaskIntoConstraints = false
        return vstack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        container.addArrangedSubview(iconImageView)
        container.addArrangedSubview(nameLabel)

        addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: topAnchor),
            container.bottomAnchor.constraint(equalTo: bottomAnchor),
            container.leadingAnchor.constraint(equalTo: leadingAnchor),
            container.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(name: String, image: UIImage) {
        nameLabel.text = name
        iconImageView.image = image

        let color = isSelected ? UIColor.accent : UIColor.label.withAlphaComponent(0.38)
        iconImageView.tintColor = color
        nameLabel.textColor = color
    }
}
