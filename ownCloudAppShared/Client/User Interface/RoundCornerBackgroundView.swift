//
//  RoundCornerBackgroundView.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 21.09.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
//

/*
 * Copyright (C) 2026, ownCloud GmbH.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 */

import UIKit

public struct CornerRadius {
	var radii: CGSize
	var corners: UIRectCorner

	static let standard : CornerRadius = .identical(with: 10)

	static func identical(with radius: CGFloat) -> CornerRadius {
		return CornerRadius(radii: CGSize(width: radius, height: radius), corners: .allCorners)
	}
	static func topOnly(with radius: CGFloat) -> CornerRadius {
		return CornerRadius(radii: CGSize(width: radius, height: radius), corners: [.topLeft, .topRight])
	}
	static func bottomOnly(with radius: CGFloat) -> CornerRadius {
		return CornerRadius(radii: CGSize(width: radius, height: radius), corners: [.bottomLeft, .bottomRight])
	}
}

public class RoundCornerBackgroundView: UIView, Themeable {
	var cornerRadius: CornerRadius {
		didSet {
			setNeedsDisplay()
		}
	}
	var fillColor: UIColor? {
		didSet {
			setNeedsDisplay()
		}
	}
	var fillColorPicker: ThemeColorPicker? {
		didSet {
			setNeedsDisplay()
		}
	}
	public var fillImage: UIImage? {
		didSet {
			setNeedsDisplay()
		}
	}

	typealias ThemeColorPicker = (_ theme: Theme, _ collection: ThemeCollection, _ event: ThemeEvent) -> UIColor?

	init(with radius: CornerRadius = .standard, fillColor: UIColor? = nil, fillColorPicker: ThemeColorPicker? = nil) {
		self.fillColor = fillColor
		self.cornerRadius = radius

		super.init(frame: .zero)
		translatesAutoresizingMaskIntoConstraints = false
		isOpaque = false

		self.fillColorPicker = fillColorPicker

		if fillColor != nil {
			_registered = true // Do not register for dynamic coloring when a fill color is provided
		}
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	public override func draw(_ rect: CGRect) {
		let bezierPath = UIBezierPath(roundedRect: bounds, byRoundingCorners: cornerRadius.corners, cornerRadii: cornerRadius.radii)

		if let fillImage {
			func sizeThatFills(srcSize: CGSize, dstSize: CGSize) -> CGSize {
				var fillSize = srcSize

				fillSize.height = fillSize.height * dstSize.width / fillSize.width
				fillSize.width = dstSize.width

				if fillSize.height < dstSize.height {
					fillSize.width = fillSize.width * dstSize.height / fillSize.height
					fillSize.height = dstSize.height
				}

				return fillSize
			}

			let bounds = bounds
			let fillSize = sizeThatFills(srcSize: fillImage.size, dstSize: bounds.size)
			var drawRect: CGRect = CGRect()

			drawRect.origin.x = bounds.origin.x + (bounds.size.width - fillSize.width) / 2.0
			drawRect.origin.y = bounds.origin.y + (bounds.size.height - fillSize.height) / 2.0
			drawRect.size = fillSize

			bezierPath.addClip()
			fillImage.draw(in: drawRect)
		}

		fillColor?.setFill()
		bezierPath.fill()
	}

	private var _registered = false
	public override func didMoveToWindow() {
		super.didMoveToWindow()

		if window != nil, !_registered {
			_registered = true

			Theme.shared.register(client: self, applyImmediately: true)
		}
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		if let fillColorPicker {
			if let pickedColor = fillColorPicker(theme, collection, event) {
				fillColor = pickedColor
			}
		} else {
			if let cssColor = collection.css.getColor(.fill, for: self) {
				fillColor = cssColor
			}
		}
	}
}
