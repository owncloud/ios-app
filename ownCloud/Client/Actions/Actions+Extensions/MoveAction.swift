//
//  MoveAction.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 12/11/2018.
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

import ownCloudSDK
import ownCloudAppShared

class MoveAction : Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.move") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String? { return OCLocalizedString("Move", nil) }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.moreItem, .moreDetailItem, .moreFolder, .multiSelection, .dropAction, .keyboardShortcut, .contextMenuItem, .accessibilityCustomAction] }
	override class var keyCommand : String? { return "V" }
	override class var keyModifierFlags: UIKeyModifierFlags? { return [.command, .alternate] }

	// MARK: - Extension matching
	override class func applicablePosition(forContext: ActionContext) -> ActionPosition {
		if forContext.containsRoot {
			return .none
		}

		if !forContext.allItemsMoveable || !forContext.allItemsDeleteable {
			return .none
		}

		return .middle
	}

	// MARK: - Action implementation
	override func run() {
		guard context.items.count > 0, let clientContext = context.clientContext, let bookmark = context.core?.bookmark else {
			self.completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		let items = context.items
		let driveID = items.first?.driveID
		var startLocation: OCLocation
		var baseContext: ClientContext?

		if let driveID {
			// Limit to same drive
			startLocation = .drive(driveID, bookmark: bookmark)
			baseContext = clientContext
		} else {
			// Limit to account
			startLocation = .account(bookmark)
		}

		var titleText: String

		if items.count > 1 {
			titleText = OCLocalizedFormat("Move {{itemCount}} items", ["itemCount" : "\(items.count)"])
		} else {
			titleText = OCLocalizedFormat("Move \"{{itemName}}\"", ["itemName" : items.first?.name?.redacted() ?? "?"])
		}

		let locationPicker = ClientLocationPicker(location: startLocation, selectButtonTitle: OCLocalizedString("Move here", nil), headerTitle: titleText, headerSubTitle: OCLocalizedString("Select target.", nil), avoidConflictsWith: items, choiceHandler: { (selectedDirectoryItem, location, _, cancelled) in
			guard !cancelled, let selectedDirectoryItem else {
				self.completed(with: NSError(ocError: OCError.cancelled))
				return
			}

			items.forEach({ (item) in
				guard let itemName = item.name else {
					return
				}

				if let progress = self.core?.move(item, to: selectedDirectoryItem, withName: itemName, options: nil, resultHandler: { (error, _, _, _) in
					if error != nil {
						Log.error("Error \(String(describing: error)) moving \(String(describing: itemName)) to \(String(describing: location))")
					}
				}) {
					self.publish(progress: progress)
				}
			})

			self.completed()
		})

		locationPicker.present(in: clientContext, baseContext: baseContext)
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(named: "folder")?.withRenderingMode(.alwaysTemplate)
	}
}
