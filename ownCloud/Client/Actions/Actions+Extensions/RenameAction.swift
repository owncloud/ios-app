//
//  RenameAction.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 15/11/2018.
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

class RenameAction : Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.rename") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String? { return OCLocalizedString("Rename", nil) }
	override class var keyCommand : String? { return "\r" }
	override class var keyModifierFlags: UIKeyModifierFlags? { return [.command] }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.moreItem, .moreDetailItem, .moreFolder, .keyboardShortcut, .contextMenuItem, .accessibilityCustomAction] }

	// MARK: - Extension matching
	override class func applicablePosition(forContext: ActionContext) -> ActionPosition {
		if forContext.items.count > 1 {
			return .none
		}
		if forContext.items.filter({return $0.isRoot || !$0.permissions.contains(.rename)}).count > 0 {
			return .none

		}
		// Examine items in context
		return .middle
	}

	// MARK: - Action implementation
	override func run() {
		guard context.items.count > 0, let viewController = context.viewController, let core = self.core else {
			self.completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		let item = context.items[0]
		let rootItem = item.parentItem(from: core)

		guard rootItem != nil else {
			self.completed(with: NSError(ocError: .itemNotFound))
			return
		}

		let renameViewController = NamingViewController(with: item, core: self.core, stringValidator: { name in
			if name.contains("/") || name.contains("\\") {
				return (false, nil, OCLocalizedString("File name cannot contain / or \\", nil))
			} else {
				if let rootItem = rootItem {
					if ((try? self.core?.cachedItem(inParent: rootItem, withName: name, isDirectory: true)) != nil) ||
					   ((try? self.core?.cachedItem(inParent: rootItem, withName: name, isDirectory: false)) != nil) {
						return (false, OCLocalizedString("Item with same name already exists", nil), OCLocalizedString("An item with the same name already exists in this location.", nil))
					}
				}

				return (true, nil, nil)
			}
		}, completion: { newName, _ in
			guard newName != nil else {
				return
			}

			if let progress = self.core?.move(item, to: rootItem!, withName: newName!, options: nil, resultHandler: { (error, _, _, _) in
				if error != nil {
					Log.log("Error \(String(describing: error)) renaming \(String(describing: item.path))")
				}
			}) {
				self.publish(progress: progress)
			}

			self.completed()
		})

		renameViewController.navigationItem.title = OCLocalizedString("Rename", nil)

		let navigationController = ThemeNavigationController(rootViewController: renameViewController)
		navigationController.modalPresentationStyle = .formSheet

		viewController.present(navigationController, animated: true)
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(systemName: "pencil")?.withRenderingMode(.alwaysTemplate)
	}
}
