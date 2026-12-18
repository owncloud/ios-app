//
//  NSObject+ThemeCSS.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 19.03.23.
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
import ownCloudSDK

public protocol ThemeCSSAutoSelector {
	var cssAutoSelectors: [ThemeCSSSelector] { get }
}

public protocol ThemeCSSChangeObserver {
	func cssSelectorsChanged()
}

extension NSObject {
	private static let associatedKeyCssSelectors = malloc(1)!

	public var activeThemeCSS: ThemeCSS {
		return Theme.shared.activeCollection.css
	}

	public func getThemeCSSColor(_ property: ThemeCSSProperty, selectors: [ThemeCSSSelector]? = nil, state stateSelectors: [ThemeCSSSelector]? = nil) -> UIColor? {
		return activeThemeCSS.getColor(property, selectors: selectors, state: stateSelectors, for: self)
	}

	public var cssSelectors: [ThemeCSSSelector]? {
		set {
			objc_setAssociatedObject(self, NSObject.associatedKeyCssSelectors, newValue, .OBJC_ASSOCIATION_RETAIN)

			if let changeObserver = self as? ThemeCSSChangeObserver {
				changeObserver.cssSelectorsChanged()
			}
		}

		get {
			var effectiveSelectors: [ThemeCSSSelector] = objc_getAssociatedObject(self, NSObject.associatedKeyCssSelectors) as? [ThemeCSSSelector] ?? []

			if let autoSelector = self as? ThemeCSSAutoSelector {
				effectiveSelectors.insert(contentsOf: autoSelector.cssAutoSelectors, at: (effectiveSelectors.count > 0) ? (effectiveSelectors.count-1) : 0)
			}

			if let viewController = self as? UIViewController, viewController.parent == nil, viewController.presentingViewController != nil {
				effectiveSelectors.insert(.modal, at: 0)
			}

			return effectiveSelectors
		}
	}

	public var cssSelector: ThemeCSSSelector? {
		get {
			return cssSelectors?.first
		}
		set {
			if let newValue {
				cssSelectors = [newValue]
			} else {
				cssSelectors = nil
			}
		}
	}

	private var _parentCSSObject: NSObject? {
		if let view = self as? UIView {
			if let viewController = view.next as? UIViewController, viewController.view == self {
				return viewController
			}

			return view.superview
		}

		if let viewController = self as? UIViewController {
			return viewController.view.superview // viewController.parent?.view
		}

		return nil
	}

	public var cascadingStyleSelectors: [ThemeCSSSelector] {
		var obj: NSObject? = self
		var cascadingStyleSelectors: [ThemeCSSSelector] = [.all]

		while obj != nil {
			if let styleSelectors = obj?.cssSelectors {
				for addSelector in styleSelectors.reversed() {
					if !cascadingStyleSelectors.contains(addSelector) {
						cascadingStyleSelectors.insert(addSelector, at: 1)
					}
				}
			}

			obj = obj?._parentCSSObject
		}

		return cascadingStyleSelectors
	}

	@objc public var cssDescription: String {
		let selectors = (cascadingStyleSelectors.compactMap({ selector in
			return selector.rawValue as NSString
		}) as NSArray).componentsJoined(by: ".")

		let properties: [ThemeCSSProperty] = [
			.stroke, .fill, .cornerRadius
		]

		var records = ""

		for property in properties {
			records += "- \(property.rawValue): "
			if let record = Theme.shared.activeCollection.css.get(property, for: self) {
				records += "\((record.selectors.compactMap({ selector in selector.rawValue }) as NSArray).componentsJoined(by: ".")) -> \(record.value != nil ? record.value! : "-")"
			} else {
				records += "-"
			}
			records += "\n"
		}

		return "Selectors: \(selectors)\nMatching:\n\(records)"
	}

	@objc public func cssDescription(extraSelectors: [String]? = nil, stateSelectors: [String]? = nil) -> String {
		let selectors = (cascadingStyleSelectors.compactMap({ selector in
			return selector.rawValue as NSString
		}) as NSArray).componentsJoined(by: ".")

		let properties: [ThemeCSSProperty] = [
			.stroke, .fill, .cornerRadius
		]

		var records = ""

		for property in properties {
			records += "- \(property.rawValue): "
			if let record = Theme.shared.activeCollection.css.get(property,
				selectors: extraSelectors?.compactMap({string in return ThemeCSSSelector(rawValue: string)}),
				state: stateSelectors?.compactMap({string in return ThemeCSSSelector(rawValue: string)}),
				for: self) {
				records += "\((record.selectors.compactMap({ selector in selector.rawValue }) as NSArray).componentsJoined(by: ".")) -> \(record.value != nil ? record.value! : "-")"
			} else {
				records += "-"
			}
			records += "\n"
		}

		return "Selectors: \(selectors)\nMatching:\n\(records)"
	}
}
