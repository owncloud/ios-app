//
//  AppStateActionRestoreNavigationBookmark.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 09.02.23.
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

public class AppStateActionRestoreNavigationBookmark: AppStateAction {
	var navigationBookmark: BrowserNavigationBookmark?

	public init(navigationBookmark: BrowserNavigationBookmark, children: [AppStateAction]? = nil) {
		super.init(with: children)
		self.navigationBookmark = navigationBookmark
	}

	override open class var supportsSecureCoding: Bool {
		return true
	}

	public required init?(coder: NSCoder) {
		navigationBookmark = coder.decodeObject(of: BrowserNavigationBookmark.self, forKey: "navigationBookmark")
		super.init(coder: coder)
	}

	override public func encode(with coder: NSCoder) {
		super.encode(with: coder)
		coder.encode(navigationBookmark, forKey: "navigationBookmark")
	}

	override public func perform(in clientContext: ClientContext, completion: @escaping AppStateAction.Completion) {
		if let navigationBookmark {
			navigationBookmark.restore(in: nil, with: clientContext, completion: { (error, viewController) in
				defer {
					completion(error, clientContext)
				}

				guard error == nil else {
					return
				}

				clientContext.pushViewControllerToNavigation(context: clientContext, provider: { context in
					return viewController
				}, push: true, animated: false)
			})
		} else {
			completion(NSError.init(ocError: .unknown), clientContext)
		}
	}
}

public extension AppStateAction {
	static func navigate(to navigationBookmark: BrowserNavigationBookmark, children: [AppStateAction]? = nil) -> AppStateActionRestoreNavigationBookmark {
		return AppStateActionRestoreNavigationBookmark(navigationBookmark: navigationBookmark, children: children)
	}
}
