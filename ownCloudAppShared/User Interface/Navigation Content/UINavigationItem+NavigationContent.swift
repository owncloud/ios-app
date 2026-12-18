//
//  UINavigationItem+NavigationContent.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 24.01.23.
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
import ownCloudApp

public extension UINavigationItem {
	var navigationContent: NavigationContent {
		let navigationContent: NavigationContent! = value(forAnnotatedProperty: "_navigationContent", withGenerator: {
			return NavigationContent(for: self)
		}) as? NavigationContent

		return navigationContent
	}

	func takeNavigationContentSnapshot(withIdentifier identifier: String, priority: NavigationContent.Priority, position: NavigationContent.Position) -> NavigationContent.Snapshot {
		let snapshot: NavigationContent.Snapshot = [
			NavigationContentItem(identifier: identifier, area: .left, priority: priority, position: position, items: leftBarButtonItems),
			NavigationContentItem(identifier: identifier, area: .right, priority: priority, position: position, items: rightBarButtonItems)
		]

		return snapshot
	}

	func applyNavigationContentSnapshot(_ snapshot: NavigationContent.Snapshot) {
		for item in snapshot {
			switch item.area {
				case .left:
					leftBarButtonItems = item.items

				case .right:
					rightBarButtonItems = item.items

				default: break
			}
		}
	}
}
