//
//  OCLocation+Interactions.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 21.11.22.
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

// MARK: - Selection > Open
extension OCLocation : DataItemSelectionInteraction {
	public func customizedOpenItem(from viewController: UIViewController?, with context: ClientContext?, animated: Bool, pushViewController: Bool, customizeViewController: ((ClientItemViewController) -> Void)?, completion: ((Bool) -> Void)?) -> UIViewController? {
		let driveContext = ClientContext(with: context, modifier: { context in
			if let driveID = self.driveID, let core = context.core {
				context.drive = core.drive(withIdentifier: driveID, attachedOnly: false)
			}
		})
		let query = OCQuery(for: self)
		DisplaySettings.shared.updateQuery(withDisplaySettings: query)

		let locationViewController = context?.pushViewControllerToNavigation(context: driveContext, provider: { context in
			let location = OCLocation(bookmarkUUID: self.bookmarkUUID, driveID: self.driveID, path: self.path)

			if location.bookmarkUUID == nil {
				location.bookmarkUUID = driveContext.core?.bookmark.uuid
			}

			let viewController = ClientItemViewController(context: context, query: query, location: location)
			viewController.navigationBookmark = BrowserNavigationBookmark.from(dataItem: location, clientContext: context, restoreAction: .open)
			viewController.revoke(in: context, when: [ .connectionClosed, .driveRemoved ])

			customizeViewController?(viewController)

			return viewController
		}, push: pushViewController, animated: animated)

		completion?(true)

		return locationViewController
	}

	public func openItem(from viewController: UIViewController?, with context: ClientContext?, animated: Bool, pushViewController: Bool, completion: ((Bool) -> Void)?) -> UIViewController? {
		return customizedOpenItem(from: viewController, with: context, animated: animated, pushViewController: pushViewController, customizeViewController: nil, completion: completion)
	}

	public func revealItem(from viewController: UIViewController?, with context: ClientContext?, animated: Bool, pushViewController: Bool, completion: ((Bool) -> Void)?) -> UIViewController? {
		if let core = context?.core {
			if let item = try? core.cachedItem(at: self) {
				return item.revealItem(from: viewController, with: context, animated: animated, pushViewController: pushViewController, completion: completion)
			}
		}

		completion?(true)

		return nil
	}
}

// MARK: - BrowserNavigationBookmark (re)store
extension OCLocation: DataItemBrowserNavigationBookmarkReStore {
	public func store(in bookmarkUUID: UUID?, context: ClientContext?, restoreAction: BrowserNavigationBookmark.BookmarkRestoreAction) -> BrowserNavigationBookmark? {
		let navigationBookmark = BrowserNavigationBookmark(for: self, in: bookmarkUUID, restoreAction: restoreAction)
		var storeLocation = self

		// Make sure OCLocation.bookmarkUUID is set
		if storeLocation.bookmarkUUID == nil, let bookmarkUUID, let locationCopy = copy() as? OCLocation {
			locationCopy.bookmarkUUID = bookmarkUUID
			storeLocation = locationCopy
		}

		navigationBookmark?.location = storeLocation

		return navigationBookmark
	}

	public static func restore(navigationBookmark: BrowserNavigationBookmark, in viewController: UIViewController?, with context: ClientContext?, completion: ((Error?, UIViewController?) -> Void)) {
		if let location = navigationBookmark.location {
			let viewController = location.openItem(from: viewController, with: context, animated: false, pushViewController: false, completion: nil)
			completion(nil, viewController)
		} else {
			completion(NSError(ocError: .insufficientParameters), nil)
		}
	}
}
