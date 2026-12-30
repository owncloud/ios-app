//
//  ThemeCSS+SystemColors.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 26.07.23.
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

extension ThemeCSSAddress {
	func cssComponents() -> ([ThemeCSSSelector]?, ThemeCSSProperty?) {
		var components = components(separatedBy: ".")
		if components.count >= 2 {
			let propertyName = components.removeLast()
			let selectors = components.compactMap { (str) in return ThemeCSSSelector(rawValue: str) }

			return (selectors, ThemeCSSProperty(rawValue: propertyName))
		}

		return (nil, nil)
	}
}

extension ThemeCSS {
	func add(color: UIColor, address: ThemeCSSAddress) {
		let (selectors, property) = address.cssComponents()

		if let selectors, let property {
			self.add(record: ThemeCSSRecord(selectors: selectors, property: property, value: color))
		}
	}

	func addSystemColors() {
		add(color: .systemBlue,		address: "os.color.blue")
		add(color: .systemBrown,	address: "os.color.brown")
		add(color: .systemCyan,		address: "os.color.cyan")
		add(color: .systemGreen,	address: "os.color.green")
		add(color: .systemIndigo,	address: "os.color.indigo")
		add(color: .systemMint,		address: "os.color.mint")
		add(color: .systemOrange,	address: "os.color.orange")
		add(color: .systemPink,		address: "os.color.pink")
		add(color: .systemPurple,	address: "os.color.purple")
		add(color: .systemRed,		address: "os.color.red")
		add(color: .systemTeal,		address: "os.color.teal")
		add(color: .systemYellow,	address: "os.color.yellow")
		add(color: .systemGray,		address: "os.color.gray1")
		add(color: .systemGray2,	address: "os.color.gray2")
		add(color: .systemGray3,	address: "os.color.gray3")
		add(color: .systemGray4,	address: "os.color.gray4")
		add(color: .systemGray5,	address: "os.color.gray5")
		add(color: .systemGray6,	address: "os.color.gray6")

		add(color: .clear,		address: "os.color.clear") // transparent
	}
}
