//
//  PageSliderView.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/12/26.
//

import UIKit

protocol PageSliderViewDelegate: AnyObject {
    func pageSliderView(_ sender: PageSliderView, pageIndexDidChange pageIndex: Int)
}

class PageSliderView: UIView {

    private let currentPageLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    private let totalPagesLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    private let slider = TickedSlider()

    weak var delegate: PageSliderViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        slider.delegate = self
        setupViews()
        slider.minimumValue = 0
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        let stackView = UIStackView(arrangedSubviews: [
            currentPageLabel,
            slider,
            totalPagesLabel
        ])

        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor),

            currentPageLabel.widthAnchor.constraint(equalToConstant: 32),
            totalPagesLabel.widthAnchor.constraint(equalToConstant: 32)
        ])
    }

    // 0th based
    func update(currentPageIndex: Int? = nil, pageCount: Int? = nil) {
        guard let currentPageIndex, let pageCount else {
            slider.value = 0
            currentPageLabel.text = "-"
            totalPagesLabel.text = "-"
            return
        }

        update(currentPageIndex: currentPageIndex)

        slider.maximumValue = Float(pageCount - 1)
        slider.numberOfTicks = pageCount

        totalPagesLabel.text = "\(pageCount)"
    }

    func update(currentPageIndex: Int) {
        slider.value = Float(currentPageIndex)
        currentPageLabel.text = "\(currentPageIndex + 1)"
    }
}

extension PageSliderView: TickedSliderDelegate {
    func tickedSlider(_ sender: TickedSlider, valueDidChange value: Float) {
        update(currentPageIndex: Int(value))
        delegate?.pageSliderView(self, pageIndexDidChange: Int(value))
    }
}
