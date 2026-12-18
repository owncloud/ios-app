//
//  ThemeStyle.swift
//  ownCloud
//
//  Created by Felix Schwarz on 29.10.18.
//  Copyright © 2018 ownCloud GmbH. All rights reserved.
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

public typealias ThemeStyleIdentifier = String

public class ThemeStyle : NSObject {
	public var identifier: ThemeStyleIdentifier
	public var localizedName: String

	public var lightColor: UIColor
	public var darkColor: UIColor
	public var themeStyle: ThemeCollectionStyle

	public var darkStyleIdentifier: String?

	public var styles : NSDictionary?

	public var useSystemColors: Bool
	public var systemTintColor: UIColor?

	public var cssRecordStrings: [String]?

	public init(styleIdentifier: String, darkStyleIdentifier darkIdentifier: String? = nil, localizedName name: String, lightColor lColor: UIColor, darkColor dColor: UIColor, themeStyle style: ThemeCollectionStyle = .light, useSystemColors: Bool = false, systemTintColor: UIColor? = nil, interfaceStyles: NSDictionary? = nil, cssRecordStrings: [String]? = nil) {
		self.identifier = styleIdentifier
		self.darkStyleIdentifier = darkIdentifier
		self.localizedName = name
		self.lightColor = lColor
		self.darkColor = dColor
		self.themeStyle = style
		self.useSystemColors = useSystemColors
		self.systemTintColor = systemTintColor
		self.styles = interfaceStyles
		self.cssRecordStrings = cssRecordStrings
	}
}

public extension String {
	var colorFromHex : UIColor? {
		if self.hasPrefix("#"), self.count == 7 {
			// Format: #RRGGBB
			if let hexRGB = UInt(self.replacingOccurrences(of: "#", with: ""), radix: 16) {
				return UIColor(hex: hexRGB)
			}
		} else if self.count == 6 {
			// Format: RRGGBB
			if let hexRGB = UInt(self, radix: 16) {
				return UIColor(hex: hexRGB)
			}
		}

		if self.hasPrefix("#"), self.count == 9 {
			// Format: #RRGGBBAA
			if let hexRGB = UInt(self.replacingOccurrences(of: "#", with: ""), radix: 16) {
				return UIColor(hexa: hexRGB)
			}
		} else if self.count == 8 {
			// Format: RRGGBBAA
			if let hexRGB = UInt(self, radix: 16) {
				return UIColor(hexa: hexRGB)
			}
		}

		return nil
	}
}

public extension ThemeCSSRecord {
	static func from(_ cssRecordStrings: [String]) -> [ThemeCSSRecord]? {
		// Format: selector1.selector2.property: value
		var records: [ThemeCSSRecord] = []

		let whitespace = CharacterSet.whitespaces

		for recordString in cssRecordStrings {
			let recordString = recordString as NSString
			let separatorIndex = recordString.range(of: ":").location

			if separatorIndex != -1 {
				let selectionAndPropertyPart = recordString.substring(to: separatorIndex)
				let valuePart = recordString.substring(from: separatorIndex+1).trimmingCharacters(in: whitespace)

				if let record = ThemeCSSRecord(with: selectionAndPropertyPart, value: valuePart) {
					records.append(record)
				}
			}
		}

		return records.count > 0 ? records : nil
	}
}

public extension ThemeCollection {
	convenience init(with style: ThemeStyle) {
		self.init(darkBrandColor: style.darkColor, lightBrandColor: style.lightColor, style: style.themeStyle, interfaceStyles: style.styles, useSystemColors: style.useSystemColors, systemTintColor: style.systemTintColor)

		if let cssRecordStrings = style.cssRecordStrings, let records = ThemeCSSRecord.from(cssRecordStrings) {
			css.add(records: records)
		}
	}
}
