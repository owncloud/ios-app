//
//  OptionGroup.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 20.04.23.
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

open class OptionGroup: NSObject {
	open var items: [OptionItem] = [] {
		willSet {
			for item in items {
				item.group = nil
			}
		}
		didSet {
			for item in items {
				item.group = self
			}
		}
	}

	open var chosenItems: [OptionItem] {
		get {
			return items.filter({ item in
				return item.state
			})
		}

		set {
			for item in items {
				item.state = newValue.contains(item)
			}
		}
	}

	open var chosenValues: [Any] {
		get {
			return chosenItems.filter({ item in
				return item.state && (item.value != nil)
			}).map({ item in
				return item.value!
			})
		}

		set {

			chosenItems = items.filter({ item in
				if let value = item.value {
					return (newValue as NSArray).contains(value)
				}
				return false
			})
		}
	}

	open var changeAction: ((_ group: OptionGroup, _ selectedItem: OptionItem) -> Void)?

	func update(with selectedItem: OptionItem) {
		// Toggle
		if selectedItem.kind == .toggle || selectedItem.kind == .single {
			changeAction?(self, selectedItem)
			return
		}

		// Multiple choice
		for item in items {
			if item != selectedItem, item.kind == selectedItem.kind {
				item.state = false
			}
		}

		changeAction?(self, selectedItem)
	}
}
