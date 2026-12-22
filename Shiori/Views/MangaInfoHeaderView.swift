//
//  MangaInfoHeaderView.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/10/26.
//

import UIKit

protocol MangaInfoHeaderViewDelegate: AnyObject {
    func mangaInfoHeaderView(_ headerView: MangaInfoHeaderView, didTapLibraryButton: Bool)
}

class MangaInfoHeaderView: UIView {
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        return label
    }()

    let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.label.withAlphaComponent(0.78)
//        label.font = .systemFont(ofSize: <#T##CGFloat#>)
        return label
    }()

    let authorImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "person"))
        imageView.tintColor = UIColor.label.withAlphaComponent(0.78)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 16),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor)
        ])
        return imageView
    }()

    let artistLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.label.withAlphaComponent(0.78)
        return label
    }()

    let artistImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "paintbrush.pointed.fill"))
        imageView.tintColor = UIColor.label.withAlphaComponent(0.78)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 16),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor)
        ])
        return imageView
    }()

    let statusImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "clock"))
        imageView.tintColor = UIColor.label.withAlphaComponent(0.78)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 16),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor)
        ])
        return imageView
    }()

    let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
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

    let sourceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.label.withAlphaComponent(0.78)
        return label
    }()

    let descriptionLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 3
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor.label.withAlphaComponent(0.78)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionToggleButton: UIButton = {
        var configuration = UIButton.Configuration.plain()

        configuration.image = UIImage(
            systemName: "chevron.down",
            withConfiguration: UIImage.SymbolConfiguration(
                pointSize: 12,
                weight: .semibold
            )
        )
        configuration.baseForegroundColor = .white
        configuration.contentInsets = NSDirectionalEdgeInsets(
            top: 8,
            leading: 8,
            bottom: 8,
            trailing: 8
        )

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.accessibilityLabel = "Show more"

        return button
    }()

    private let descriptionContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let descriptionGradientLayer = CAGradientLayer()

    private var isDescriptionExpanded = false

    var onHeightChange: (() -> Void)?

    let coverImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12.0
        imageView.widthAnchor.constraint(equalToConstant: 100).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: 150).isActive = true
        return imageView
    }()

    let statusContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 4
        return hstack
    }()

    let statusSourceContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 4
        return hstack
    }()

    let authorContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 4
        return hstack
    }()

    let artistContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 4
        return hstack
    }()

    let infoContainer: UIStackView = {
        let vstack = UIStackView()
        vstack.axis = .vertical
        vstack.spacing = 8
        vstack.alignment = .leading
        return vstack
    }()

    let coverInfoContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.alignment = .center
        hstack.spacing = 16
        return hstack
    }()

    lazy var libraryButton: IconLabelButton = {
        let button = IconLabelButton()
        button.update(name: "-", image: UIImage(systemName: "heart")!)
        button.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.delegate?.mangaInfoHeaderView(self, didTapLibraryButton: true)
        }, for: .touchUpInside)
        return button
    }()

    let refreshButton: UIControl = {
//        let button = MangaActionButton(title: "N/A", image: UIImage(systemName: "hourglass"))
//        return button
        let button = IconLabelButton()
        button.update(name: "N/A", image: UIImage(systemName: "hourglass")!)
        return button
    }()

    let trackerButton: UIControl = {
//        let button = MangaActionButton(title: "Tracking", image: UIImage(systemName: "arrow.trianglehead.2.counterclockwise"))
//        return button
        let button = IconLabelButton()
        button.update(name: "Tracking", image: UIImage(systemName: "arrow.trianglehead.2.counterclockwise")!)
        return button
    }()

    let webViewButton: UIControl = {
//        let button = MangaActionButton(title: "WebView", image: UIImage(systemName: "globe.americas.fill"))
//        return button
        let button = IconLabelButton()
        button.update(name: "WebView", image: UIImage(systemName: "globe.americas.fill")!)
        return button
    }()

    let readButton: UIButton = {
        var config: UIButton.Configuration

        if #available(iOS 26.0, *) {
            config = UIButton.Configuration.prominentGlass()
        } else {
            config = UIButton.Configuration.plain()
        }

        config.title = "Start reading"
        config.baseBackgroundColor = .tintColor
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule

        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .systemFont(ofSize: 16, weight: .semibold)
            return attributes
        }

        config.contentInsets = NSDirectionalEdgeInsets(
            top: 12,
            leading: 24,
            bottom: 12,
            trailing: 24
        )

        return UIButton(configuration: config)
    }()

    let buttonsContainer: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.distribution = .fillEqually
        hstack.isLayoutMarginsRelativeArrangement = true
        hstack.layoutMargins = UIEdgeInsets(
            top: 0,
            left: 8,
            bottom: 0,
            right: 8
        )
        return hstack
    }()

    let genresScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceHorizontal = true
        scrollView.alwaysBounceVertical = false
        scrollView.clipsToBounds = false
//        scrollView.directionalLockEnabled = true
        return scrollView
    }()

    let genresContainer: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    let container: UIStackView = {
        let vstack = UIStackView()
        vstack.axis = .vertical
        vstack.translatesAutoresizingMaskIntoConstraints = false
        vstack.spacing = 16
        return vstack
    }()

    private var descriptionToggleBottomConstraint: NSLayoutConstraint!

    private var imageTask: Task<Void, Never>?

    weak var delegate: MangaInfoHeaderViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)

        authorContainer.addArrangedSubview(authorImageView)
        authorContainer.addArrangedSubview(authorLabel)

        artistContainer.addArrangedSubview(artistImageView)
        artistContainer.addArrangedSubview(artistLabel)

        statusContainer.addArrangedSubview(statusImageView)
        statusContainer.addArrangedSubview(statusLabel)

        statusSourceContainer.addArrangedSubview(statusContainer)
        statusSourceContainer.addArrangedSubview(separatorLabel)
        statusSourceContainer.addArrangedSubview(sourceLabel)

        infoContainer.addArrangedSubview(titleLabel)
        infoContainer.addArrangedSubview(authorContainer)
        infoContainer.addArrangedSubview(artistContainer)
        infoContainer.addArrangedSubview(statusSourceContainer)

        coverInfoContainer.addArrangedSubview(coverImageView)
        coverInfoContainer.addArrangedSubview(infoContainer)

        descriptionContainer.addSubview(descriptionLabel)
        descriptionContainer.addSubview(descriptionToggleButton)

        descriptionToggleButton.addTarget(
            self,
            action: #selector(toggleDescription),
            for: .touchUpInside
        )

        descriptionToggleBottomConstraint = descriptionToggleButton.bottomAnchor.constraint(equalTo: descriptionContainer.bottomAnchor, constant: 6)

        NSLayoutConstraint.activate([
            // Description fills its container.
            descriptionLabel.topAnchor.constraint(equalTo: descriptionContainer.topAnchor),
            descriptionLabel.leadingAnchor.constraint(equalTo: descriptionContainer.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: descriptionContainer.trailingAnchor),
            descriptionLabel.bottomAnchor.constraint(equalTo: descriptionContainer.bottomAnchor),

            descriptionToggleButton.centerXAnchor.constraint(equalTo: descriptionContainer.centerXAnchor),
            descriptionToggleBottomConstraint,
            descriptionToggleButton.widthAnchor.constraint(equalToConstant: 42),
            descriptionToggleButton.heightAnchor.constraint(equalToConstant: 42)
        ])

        descriptionToggleButton.addTarget(
            self,
            action: #selector(toggleDescription),
            for: .touchUpInside
        )

        buttonsContainer.addArrangedSubview(libraryButton)
        buttonsContainer.addArrangedSubview(refreshButton)
        buttonsContainer.addArrangedSubview(trackerButton)
        buttonsContainer.addArrangedSubview(webViewButton)

        genresScrollView.addSubview(genresContainer)

        NSLayoutConstraint.activate([
            genresContainer.topAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.topAnchor),
            genresContainer.bottomAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.bottomAnchor),
            genresContainer.leadingAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.leadingAnchor),
            genresContainer.trailingAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.trailingAnchor),
            genresContainer.heightAnchor.constraint(equalTo: genresScrollView.frameLayoutGuide.heightAnchor),

            genresScrollView.heightAnchor.constraint(equalToConstant: 40)
        ])

        container.addArrangedSubview(coverInfoContainer)
        container.addArrangedSubview(buttonsContainer)
        container.addArrangedSubview(descriptionContainer)
        container.addArrangedSubview(genresScrollView)
        container.addArrangedSubview(readButton)

        addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: layoutMarginsGuide.topAnchor),
            container.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor, constant: 8),
            container.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor, constant: -8)
        ])

        setupDescriptionGradient()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupDescriptionGradient() {
        descriptionGradientLayer.colors = [
            UIColor(resource: .background).withAlphaComponent(0).cgColor,
            UIColor(resource: .background).cgColor
        ]

        descriptionGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        descriptionGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)

        descriptionLabel.layer.addSublayer(descriptionGradientLayer)
    }

    @objc private func toggleDescription() {
        isDescriptionExpanded.toggle()
        descriptionLabel.numberOfLines = isDescriptionExpanded ? 0 : 3
        descriptionGradientLayer.isHidden = isDescriptionExpanded
        updateDescriptionToggleButton()
        setNeedsLayout()

        onHeightChange?()
    }

    private func updateDescriptionToggleButton() {
        let symbol = isDescriptionExpanded ? "chevron.up" : "chevron.down"

        var configuration = descriptionToggleButton.configuration
        configuration?.image = UIImage(
            systemName: symbol,
            withConfiguration: UIImage.SymbolConfiguration(
                pointSize: 12,
                weight: .semibold
            )
        )

        descriptionToggleButton.configuration = configuration
        descriptionToggleButton.accessibilityLabel = isDescriptionExpanded ? "Show less" : "Show more"
        descriptionToggleBottomConstraint.constant = isDescriptionExpanded ? 18 : 12
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        descriptionGradientLayer.frame = CGRect(
            x: 0,
            y: max(0, descriptionLabel.bounds.height - 36),
            width: descriptionLabel.bounds.width,
            height: min(36, descriptionLabel.bounds.height)
        )

        updateDescriptionDisclosureVisibility()
    }

    private func updateDescriptionDisclosureVisibility() {
        guard let text = descriptionLabel.text,
              !text.isEmpty,
              descriptionLabel.bounds.width > 0 else {
            descriptionToggleButton.isHidden = true
            descriptionGradientLayer.isHidden = true
            return
        }

        let currentNumberOfLines = descriptionLabel.numberOfLines

        descriptionLabel.numberOfLines = 0

        let fullSize = descriptionLabel.sizeThatFits(
            CGSize(
                width: descriptionLabel.bounds.width,
                height: .greatestFiniteMagnitude
            )
        )

        descriptionLabel.numberOfLines = currentNumberOfLines

        let threeLineHeight = descriptionLabel.font.lineHeight * 3

        let needsDisclosure = fullSize.height > threeLineHeight + 1

        descriptionToggleButton.isHidden = !needsDisclosure

        descriptionGradientLayer.isHidden =
            !needsDisclosure || isDescriptionExpanded
    }

    func update(manga: MangaType) {
        updateTitle(title: manga.title)
        authorLabel.text = manga.author


        if let artist = manga.artist {
            artistLabel.text = artist
        } else {
            // Hidden views still participate in Auto Layout constraints and take up space in the view hierarchy—unless they are inside a UIStackView, which automatically collapses space for hidden arranged subviews.
            artistContainer.isHidden = true
//            infoContainer.removeArrangedSubview(artistContainer)
//            artistContainer.removeFromSuperview()
        }

        updateInLibraryButton(inLibrary: manga.inLibrary)

        statusLabel.text = manga.status.rawValue.capitalized
        sourceLabel.text = "Weeb Central" // TODO: Pass SourceType
        
//        descriptionLabel.text = manga.description
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = 20
        paragraphStyle.maximumLineHeight = 20

        descriptionLabel.attributedText = NSAttributedString(
            string: manga.description ?? "",
            attributes: [.paragraphStyle: paragraphStyle]
        )


        isDescriptionExpanded = false
        descriptionLabel.numberOfLines = 3

        updateDescriptionToggleButton()
        setNeedsLayout()

        genresContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for genre in manga.genre {
            let genreButton = GenreButton(title: genre)
            genresContainer.addArrangedSubview(genreButton)
        }

        updateThumbnail(thumbnailUrl: manga.thumbnailUrl)
    }

    func updateTitle(title: String) {
        titleLabel.text = title
    }

    func updateThumbnail(thumbnailUrl: String?) {
        imageTask?.cancel()

        guard coverImageView.image == nil,
              let url = thumbnailUrl.flatMap({ URL(string: "\(SuwayomiClient.baseUrl)\($0)") })
                else {
            return
        }

        imageTask = Task { [weak self] in
            do {
                let image = try await ImageCache.shared.image(for: url)

                guard !Task.isCancelled,
                      let self
                else {
                    return
                }

                self.coverImageView.image = image
                print("Timmy got cover image")
            } catch {
                guard !Task.isCancelled else {
                    return
                }

                print("Failed to load thumbnail: \(error)")
            }
        }
    }

    func updateInLibraryButton(inLibrary: Bool) {
        libraryButton.isSelected = inLibrary

        libraryButton.update(
            name: inLibrary ? "In Library" : "Add to Libray",
            image: inLibrary ? UIImage(systemName: "heart.fill")! : UIImage(systemName: "heart")!
        )
    }
}
