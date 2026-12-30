//
//  RemoveFromSidebarAction.swift
//  ownCloud
//
//  Created by Felix Schwarz on 09.04.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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
import ownCloudAppShared

class RemoveFromSidebarAction: Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.removeFromSidebar") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String? { return OCLocalizedString("Remove from sidebar", nil) }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.contextMenuItem, .moreItem, .accessibilityCustomAction] }

	// MARK: - Extension matching
	override class func applicablePosition(forContext context: ActionContext) -> ActionPosition {
		guard context.items.count > 0 else {
			return .none
		}

		var sidebarItemLocationStrings: [String]?

		for item in context.items {
			if item.type != .collection {
				return .none
			}

			if sidebarItemLocationStrings == nil {
				sidebarItemLocationStrings = context.core?.vault.sidebarItems?.compactMap({ item in
					return item.location?.string
				})

				if sidebarItemLocationStrings == nil {
					return .none
				}
			}

			if let sidebarItemLocationStrings, let itemLocationString = item.location?.string {
				if sidebarItemLocationStrings.contains(itemLocationString) {
					return .middle
				}
			}
		}

		return .none
	}

	// MARK: - Action implementation
	override func run() {
		guard context.items.count > 0, let core = core, let sidebarItems = context.core?.vault.sidebarItems else {
			completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		for item in context.items {
			if let location = item.location {
				location.bookmarkUUID = context.core?.bookmark.uuid
				for sidebarItem in sidebarItems {
					if sidebarItem.location == location {
						core.vault.delete(sidebarItem)
						break
					}
				}
			}
		}
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(named: "sidebar.leading.badge.minus")?.withRenderingMode(.alwaysTemplate)
	}

}
