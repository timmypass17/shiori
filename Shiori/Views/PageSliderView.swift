//
//  PageSliderView.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/12/26.
//

import UIKit

protocol PageSliderViewDelegate: AnyObject {
    func pageSliderView(_ sender: PageSliderView, valueDidChange value: Float)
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

    func update(current: Int, min: Int, max: Int) {
        update(current: current)

        slider.minimumValue = Float(min)
        slider.maximumValue = Float(max)
        slider.numberOfTicks = max

        totalPagesLabel.text = "\(max + 1)"
    }

    func update(current: Int) {
        slider.value = Float(current)
        currentPageLabel.text = "\(current + 1)"
    }
}

extension PageSliderView: TickedSliderDelegate {
    func tickedSlider(_ sender: TickedSlider, valueDidChange value: Float) {
        update(current: Int(value))
        delegate?.pageSliderView(self, valueDidChange: value)
    }
}
