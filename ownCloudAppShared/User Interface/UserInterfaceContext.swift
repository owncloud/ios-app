//
//  UserInterfaceContext.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 17.07.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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

public protocol UserInterfaceContextProvider: AnyObject {
	func provideRootView() -> UIView? /// provide "root-most" view for app

	func provideCurrentWindow() -> UIWindow? // provide front-most window of the app
}

open class UserInterfaceContext: NSObject {
	static public var shared : UserInterfaceContext = {
		let context = UserInterfaceContext()

		if let provider = context as? UserInterfaceContextProvider {
			context.provider = provider
		}

		return context
	}()

	public var provider : UserInterfaceContextProvider?

	public var rootView : UIView? {
		return provider?.provideRootView()
	}

	public var currentWindow : UIWindow? {
		return provider?.provideCurrentWindow()
	}

	public var currentViewControllerForPresenting : UIViewController? {
		let viewController = currentWindow?.rootViewController

		if let navigationController = viewController as? UINavigationController, let viewController = navigationController.visibleViewController {
			return viewController
		}

		return viewController
	}
}
