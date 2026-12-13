//
//  TickedSlider.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/12/26.
//

import UIKit

protocol TickedSliderDelegate: AnyObject {
    func tickedSlider(_ sender: TickedSlider, valueDidChange value: Float)
}

class TickedSlider: UISlider {
    var numberOfTicks: Int = 20 {
        didSet { setNeedsLayout() }
    }

    var snapsToTicks: Bool = true
    var tickColor: UIColor = .systemGray3

    private var tickLayers: [CALayer] = []

    weak var delegate: TickedSliderDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        addTarget(self, action: #selector(handleValueChanged), for: .valueChanged)
//        isContinuous = false
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
//        updateTickLayers()

    }

    private func updateTickLayers() {
        tickLayers.forEach { $0.removeFromSuperlayer() }
        tickLayers.removeAll()

        guard numberOfTicks >= 2 else { return }

        let trackFrame = trackRect(forBounds: bounds)
        let tickWidth: CGFloat = 2
        let tickHeight: CGFloat = 10

        for i in 0..<numberOfTicks {
            let progress = CGFloat(i) / CGFloat(numberOfTicks - 1)
            let xPosition = trackFrame.minX + (trackFrame.width * progress) - (tickWidth / 2)
            let yPosition = trackFrame.midY - (tickHeight / 2)

            let tickLayer = CALayer()
            tickLayer.frame = CGRect(x: xPosition, y: yPosition, width: tickWidth, height: tickHeight)
            tickLayer.backgroundColor = tickColor.cgColor
            tickLayer.cornerRadius = tickWidth / 2

            // Insert at index 0 so ticks stay behind the slider thumb
            layer.insertSublayer(tickLayer, at: 0)
            tickLayers.append(tickLayer)
        }
    }

    @objc private func handleValueChanged() {
        guard snapsToTicks, numberOfTicks >= 2 else { return }
        let step = (maximumValue - minimumValue) / Float(numberOfTicks - 1)
        let snappedValue = round((value - minimumValue) / step) * step + minimumValue
        setValue(snappedValue, animated: false)
        // forward snapped value
        delegate?.tickedSlider(self, valueDidChange: snappedValue)
    }
}
