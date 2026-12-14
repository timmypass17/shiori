//
//  MangaBrowseControlsHeaderView.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/14/26.
//

import UIKit

protocol MangaBrowseControlsHeaderViewDelegate: AnyObject {
    func mangaBrowseControlsHeaderView(_ sender: MangaBrowseControlsHeaderView, didSelectSourceMangaType mangaType: FetchSourceMangaType)
    func mangaBrowseControlsHeaderView(_ sender: MangaBrowseControlsHeaderView, didSelectFilterButton mangaType: FetchSourceMangaType)

}

class MangaBrowseControlsHeaderView: UICollectionReusableView {
    static let reuseIdentifier = String(describing: MangaBrowseControlsHeaderView.self)

    private var radioButtons: [ShioriButton] = []
    private lazy var filterButton: ShioriButton = {
        let button = ShioriButton()
        button.configuration?.title = "Filter"
        button.configuration?.image = UIImage(systemName: "line.3.horizontal.decrease")
        button.addAction(UIAction { [weak self] _ in
            self?.didSelectFilterButton(button)
        }, for: .touchUpInside)
        return button
    }()

    private let options: [FetchSourceMangaType] = [.popular, .latest]

    private let container: UIStackView = {
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 8
        hstack.translatesAutoresizingMaskIntoConstraints = false
        hstack.distribution = .fillProportionally
        return hstack
    }()

    weak var delegate: MangaBrowseControlsHeaderViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)

        for (index, option) in options.enumerated() {
            let button = ShioriButton()
            button.configurationUpdateHandler = { updatedButton in
                var updatedConfig = updatedButton.configuration
                let symbolName = updatedButton.isSelected ? self.getSelectedImageName(for: option) : self.getSelectedImageName(for: option)
                updatedConfig?.image = UIImage(systemName: symbolName)
                updatedConfig?.baseForegroundColor = updatedButton.isSelected ? .accent : .label
                updatedButton.configuration = updatedConfig
            }
            button.configuration?.title = option.rawValue.capitalized
            button.tag = index
            button.isSelected = (index == 0) // Default selection

            button.addAction(UIAction { [weak self] _ in
                self?.didSelectRadioButton(button)
            }, for: .touchUpInside)

            radioButtons.append(button)
            container.addArrangedSubview(button)
        }

        container.addArrangedSubview(filterButton)

        addSubview(container)
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: layoutMarginsGuide.topAnchor),
            container.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func didSelectRadioButton(_ selectedButton: UIButton) {
        for button in radioButtons {
            button.isSelected = (button === selectedButton)
        }

        let selectedOption = options[selectedButton.tag]
        delegate?.mangaBrowseControlsHeaderView(self, didSelectSourceMangaType: selectedOption)
    }

    private func getSelectedImageName(for option: FetchSourceMangaType) -> String {
        switch option {
        case .search:
            return ""
        case .popular:
            return "heart.fill"
        case .latest:
            return "checkmark.seal.fill"
        }
    }

    private func getUnselectedImageName(for option: FetchSourceMangaType) -> String {
        switch option {
        case .search:
            return ""
        case .popular:
            return "heart"
        case .latest:
            return "checkmark.seal"
        }
    }

    private func didSelectFilterButton(_ selectedButton: UIButton) {
        delegate?.mangaBrowseControlsHeaderView(self, didSelectFilterButton: .search)
    }
}
