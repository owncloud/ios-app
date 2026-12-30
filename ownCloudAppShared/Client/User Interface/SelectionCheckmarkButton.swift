//
//  SelectionCheckmarkButton.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 12.04.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

class SelectionCheckmarkView: UIImageView, Themeable {
	private var _themeRegistered = false
	public override func didMoveToWindow() {
		super.didMoveToWindow()

		if window != nil, !_themeRegistered {
			_themeRegistered = true

			cssSelector = .selectionCheckmark
			Theme.shared.register(client: self)
		}
	}

	func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		updateImage()
	}

	var isSelected: Bool = false {
		didSet {
			updateImage()
		}
	}

	func updateImage() {
		var name: String
		var colors: [UIColor]

		let fillColor = getThemeCSSColor(.fill, state: isSelected ? [.selected] : nil) ?? .systemBlue
		let strokeColor = getThemeCSSColor(.stroke, state: isSelected ? [.selected] : nil) ?? .white

		colors = [strokeColor, fillColor]

		if isSelected {
			name = "checkmark.circle.fill"
		} else {
			name = "circle.fill"
		}

		let symbolConfig = UIImage.SymbolConfiguration(paletteColors: colors)
		let symbolImage = UIImage(systemName: name, withConfiguration: symbolConfig)

		let shadowColor = isSelected ? strokeColor : fillColor

		layer.shadowColor = shadowColor.cgColor
		layer.shadowOpacity = 1.0
		layer.shadowOffset = .zero
		layer.shadowRadius = 2

		image = symbolImage
	}
}

extension ThemeCSSSelector {
	static let selectionCheckmark = ThemeCSSSelector(rawValue: "selectionCheckmark")
}
