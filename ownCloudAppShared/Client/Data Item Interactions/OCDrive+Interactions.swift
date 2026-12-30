//
//  OCDrive+Interactions.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 30.05.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

extension OCDrive {
	func rootLocation(with context: ClientContext?) -> OCLocation {
		let location = self.rootLocation

		if location.bookmarkUUID == nil {
			location.bookmarkUUID = context?.core?.bookmark.uuid
		}

		return location
	}
}

// MARK: - Selection > Open
extension OCDrive: DataItemSelectionInteraction {
	public func openItem(from viewController: UIViewController?, with context: ClientContext?, animated: Bool, pushViewController: Bool, completion: ((Bool) -> Void)?) -> UIViewController? {
		if isDisabled {
			completion?(false)
			return nil
		}

		let rootLocation = self.rootLocation(with: context)
		return rootLocation.openItem(from: viewController, with: context, animated: animated, pushViewController: pushViewController, completion: completion)
	}
}

// MARK: - Context Menu
//extension OCDrive : DataItemContextMenuInteraction {
//	public func composeContextMenuItems(in viewController: UIViewController?, location: OCExtensionLocationIdentifier, with context: ClientContext?) -> [UIMenuElement]? {
//		guard let core = context?.core, let viewController else {
//			return nil
//		}
//		let drive = self
//		let actionsLocation = OCExtensionLocation(ofType: .action, identifier: location)
//		let actionContext = ActionContext(viewController: viewController, clientContext: context, core: core, drives: [drive], location: actionsLocation, sender: nil)
//		let actions = Action.sortedApplicableActions(for: actionContext)
//		var actionMenuActions : [UIAction] = []
//
//		for action in actions {
//			action.progressHandler = context?.actionProgressHandlerProvider?.makeActionProgressHandler()
//
//			if let menuAction = action.provideUIMenuAction() {
//				actionMenuActions.append(menuAction)
//			}
//		}
//
//		return actionMenuActions
//	}
//}
