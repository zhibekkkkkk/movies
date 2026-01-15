//
//  GradientView.swift
//  movies_oitech
//
//  Created by Zhibek Yessilzhan on 15.01.2026.
//

import UIKit

final class GradientView: UIView {
    
    override class var layerClass: AnyClass { CAGradientLayer.self }
    private var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    convenience init() {
        self.init(frame: .zero)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        gradientLayer.colors = [
            UIColor(red: 1.00, green: 154/255, blue: 158/255, alpha: 1.0).cgColor,
            UIColor(red: 250/255, green: 208/255, blue: 196/255, alpha: 1.0).cgColor,
            UIColor(red: 251/255, green: 194/255, blue: 235/255, alpha: 1.0).cgColor,
            UIColor(red: 166/255, green: 193/255, blue: 238/255, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 1, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0, y: 1)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
}
