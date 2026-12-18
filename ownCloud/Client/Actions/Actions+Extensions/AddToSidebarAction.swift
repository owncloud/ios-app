//
//  AddToSidebarAction.swift
//  ownCloud
//
//  Created by Felix Schwarz on 28.02.24.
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

class AddToSidebarAction: Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.addToSidebar") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String? { return OCLocalizedString("Add to sidebar", nil) }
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
				}) ?? []
			}

			if let sidebarItemLocationStrings, sidebarItemLocationStrings.count > 0, let itemLocationString = item.location?.string {
				if sidebarItemLocationStrings.contains(itemLocationString) {
					return .none
				}
			}
		}

		return .middle
	}

	// MARK: - Action implementation
	override func run() {
		guard context.items.count > 0, let core = core else {
			completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		for item in context.items {
			if let location = item.location {
				location.bookmarkUUID = context.core?.bookmark.uuid
				core.vault.add(OCSidebarItem(location: location))
			}
		}
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(named: "sidebar.leading.badge.plus")?.withRenderingMode(.alwaysTemplate)
	}

}
