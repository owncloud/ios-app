//
//  OpenSceneAction.swift
//  ownCloud
//
//  Created by Matthias Hühne on 10.09.19.
//  Copyright © 2019 ownCloud GmbH. All rights reserved.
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
import ownCloudAppShared

class OpenSceneAction: Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.openscene") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String { return OCLocalizedString("Open in a new Window", nil) }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.moreItem, .moreDetailItem, .keyboardShortcut, .contextMenuItem] }
	override class var keyCommand : String? { return "O" }
	override class var keyModifierFlags: UIKeyModifierFlags? { return [.command, .shift] }

	// MARK: - Extension matching
	override class func applicablePosition(forContext: ActionContext) -> ActionPosition {

		if UIDevice.current.isIpad {
			if forContext.items.count == 1 {
				return .beforeMiddle
			}
		}

		return .none
	}

	// MARK: - Action implementation
	override func run() {
		if UIDevice.current.isIpad {
			if context.items.count == 1, let item = context.items.first {
				if let bookmark = context.core?.bookmark,
				   let clientContext = context.clientContext,
				   let destinationLocationBookmark = BrowserNavigationBookmark.from(dataItem: item, clientContext: clientContext, restoreAction: .open) {
					let activity = AppStateAction(with: [
						.connection(with: bookmark, children: [
							.navigate(to: destinationLocationBookmark)
						])
					]).userActivity(with: clientContext)

					UIApplication.shared.requestSceneSessionActivation(nil, userActivity: activity, options: nil)

					completed(with: nil)
					return
				}
			}
		}

		completed(with: NSError(ocError: .insufficientParameters))
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(systemName: "uiwindow.split.2x1")?.withRenderingMode(.alwaysTemplate)
	}
}
