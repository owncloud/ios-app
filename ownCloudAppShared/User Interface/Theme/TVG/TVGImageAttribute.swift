//
//  TVGImageAttribute.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 13.02.26.
//  Copyright © 2026 ownCloud GmbH. All rights reserved.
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

public class TVGImageAttribute: NSObject {
	public enum Name: String {
		case fill = "fill"
		case stroke = "stroke"
	}

	public var name: Name
	public var varName: String?

	var dict: [String: Any]?

	weak var image: TVGImage?

	init(name: Name, dict: [String: Any], image: TVGImage? = nil) {
		self.name = name
		self.varName = dict["variable"] as? String
		self.dict = dict
		self.image = image
	}

	func color(forDark: Bool) -> UIColor? {
		guard let dict, let colorString = (dict[forDark ? "dark" : "light"] ?? dict[forDark ? "light" : "dark"] ?? dict["default"]) as? String else {
		      return nil
		}

		return UIColor(from: colorString)
	}

	func color(for themeCollection: ThemeCollection) -> UIColor? {
		if let varName,
		   let themeColor = themeCollection.css.getColor((name == .fill) ? .fill : .stroke, selectors: [ ThemeCSSSelector(rawValue: varName) ], for: image) {
		   	return themeColor
		}

		return color(forDark: themeCollection.style == .dark)
	}
}
