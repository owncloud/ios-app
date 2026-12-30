//
//  ThemeCSSRecord.swift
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

open class ThemeCSSRecord: NSObject {
	open var selectors: [ThemeCSSSelector]
	open var property: ThemeCSSProperty
	open var important: Bool

	public init(selectors: [ThemeCSSSelector], property: ThemeCSSProperty, value: Any?, important: Bool = false) {
		self.selectors = selectors
		self.property = property
		self.value = value
		self.important = important
	}

	convenience init?(with selectorString: String, value: Any) {
		var selectorsAndProperty = selectorString.components(separatedBy: ".")

		let propertyName = selectorsAndProperty.last
		selectorsAndProperty.removeLast()

		guard let propertyName else { return nil }

		let property = ThemeCSSProperty(rawValue: propertyName)

		let parsedSelectors: [ThemeCSSSelector] = selectorsAndProperty.compactMap { selectorString in
			return ThemeCSSSelector(rawValue: selectorString)
		}

		self.init(selectors: parsedSelectors, property: property, value: value)
	}

	open var value: Any?

	open func score(for inSelectors: [ThemeCSSSelector], property inProperty: ThemeCSSProperty) -> Int {
		var score: Int = 0

		if inProperty != property {
			// Not applicable
			return -1
		} else {
			// Property match
			score += 1
		}

		// Direct match of most specific (== last) selector
		if let typeSelector = inSelectors.last, selectors.last == typeSelector {
			score += 100
		}

		// Match selectors
		for selector in selectors {
			// Matches weighted by position, the farther along the higher the specificity/score,
			// so that "collection.cell" does not override "segments" for "collection.cell.segments.title"
			if let inSelectorIndex = inSelectors.firstIndex(of: selector) {
				score += (inSelectorIndex + 1) * 10
			} else {
				return -1
			}
		}

		// Important
		if important {
			score += 1000
		}

		// Property match
		return score
	}
}
