//
//  MangaGridCollectionViewCell.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

class MangaGridCollectionViewCell: MangaCollectionViewCell {
    private let gradientLayer = CAGradientLayer()

    let unreadCountLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(resource: .badgeLabel)
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let unreadBadgeView: UIView = {
        let badgeView = UIView()
        badgeView.backgroundColor = UIColor(resource: .badge)
        badgeView.layer.cornerRadius = 8
        badgeView.translatesAutoresizingMaskIntoConstraints = false
        return badgeView
    }()

    override init(frame: CGRect) {
        super.init(frame: .zero)

        coverImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(coverImageView)
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            coverImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            coverImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            coverImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            coverImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            titleLabel.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
        ])

        unreadBadgeView.addSubview(unreadCountLabel)
        contentView.addSubview(unreadBadgeView)

        NSLayoutConstraint.activate([
            unreadCountLabel.topAnchor.constraint(equalTo: unreadBadgeView.topAnchor, constant: 2),
            unreadCountLabel.bottomAnchor.constraint(equalTo: unreadBadgeView.bottomAnchor, constant: -2),
            unreadCountLabel.leadingAnchor.constraint(equalTo: unreadBadgeView.leadingAnchor, constant: 4),
            unreadCountLabel.trailingAnchor.constraint(equalTo: unreadBadgeView.trailingAnchor, constant: -4),

            unreadBadgeView.topAnchor.constraint(equalTo: coverImageView.topAnchor, constant: 4),
            unreadBadgeView.leadingAnchor.constraint(equalTo: coverImageView.leadingAnchor, constant: 4),
        ])

        setupGradient()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGradient() {
        gradientLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.8).cgColor
        ]
        gradientLayer.locations = [0.65, 1.0]
        coverImageView.layer.addSublayer(gradientLayer)
    }

    func update(title: String, imageURL: URL?, unreadCount: Int, showUnreadCount: Bool) {
        unreadCountLabel.text = "\(unreadCount)"
        unreadBadgeView.isHidden = !showUnreadCount
        update(title: title, imageURL: imageURL)
    }

    // layoutSubviews() is a UIView lifecycle method that recalculates and updates the size and position (frame) of a view's subviews and sublayers. UIKit calls this method automatically whenever a view's geometry changes—such as during initial rendering, screen rotation, or when Auto Layout constraints finish calculating final sizes.
    // Auto Layout Timing: When a view is first created in init(frame:), Auto Layout hasn't run yet, so its bounds are usually (0, 0, 0, 0). Once Auto Layout determines the actual width and height (for example, inside a UICollectionViewCell), UIKit triggers layoutSubviews().
    // Manual Layer Sizing: Unlike UIView objects, CALayer objects (like CAGradientLayer) do not participate in Auto Layout. Overriding layoutSubviews() gives you the exact moment the view's final bounds are known so you can manually resize the layer (gradientLayer.frame = bounds) to match.
    override func layoutSubviews() {
        super.layoutSubviews()
        // contentView.layoutIfNeeded() tells UIKit to immediately lay out the content view and its subviews instead of waiting for a later layout pass. If not added, coverImageView.frame and .bounds are 0.0, and gradient wont show
        contentView.layoutIfNeeded()
        gradientLayer.frame = coverImageView.bounds
    }


}
