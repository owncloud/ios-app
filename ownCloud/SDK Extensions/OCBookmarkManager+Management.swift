//
//  OCBookmarkManager+Management.swift
//  ownCloud
//
//  Created by Felix Schwarz on 22.11.22.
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
import ownCloudAppShared
import ownCloudSDK

extension OCBookmarkManager {
	public func manage(bookmark: OCBookmark, presentOn hostViewController: UIViewController, completion manageCompletion: (() -> Void)? = nil) {
		if !OCBookmarkManager.attemptLock(bookmark: bookmark, presentErrorOn: hostViewController, action: { bookmark, lockActionCompletion in
			let viewController = BookmarkInfoViewController(bookmark)
			viewController.completionHandler = {
				lockActionCompletion()
			}

			let navigationController : ThemeNavigationController = ThemeNavigationController(rootViewController: viewController)
			navigationController.modalPresentationStyle = .overFullScreen

			hostViewController.present(navigationController, animated: true, completion: {
				manageCompletion?()
			})
		}) {
			manageCompletion?()
		}
	}
}
