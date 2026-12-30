//
//  BrowserNavigationItem.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 16.01.23.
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

public protocol BrowserNavigationTrimming {
	var browserNavigationBuilder: BrowserNavigationItem.Builder? { get }
}

open class BrowserNavigationItem: NSObject {
	public typealias Builder = (_ item: BrowserNavigationItem) -> UIViewController?

	private var _viewController: UIViewController?
	open var viewController: UIViewController? {
		if let _viewController {
			return _viewController
		}

		if let builder {
			_viewController = builder(self)
			return _viewController
		}

		return nil
	}
	open var viewControllerIfLoaded: UIViewController? {
		return _viewController
	}

	open var builder: Builder?

	open var canTrimViewController: Bool {
		if builder != nil || navigationBookmark != nil {
			return true
		}

		return false
	}

	open var navigationBookmark: BrowserNavigationBookmark?

	init(viewController: UIViewController? = nil, builder: Builder? = nil, bookmark: BrowserNavigationBookmark? = nil) {
		super.init()

		_viewController = viewController
		self.builder = builder

		self.navigationBookmark = bookmark ?? viewController?.navigationBookmark

		if self.builder == nil, let trimmingSupport = viewController as? BrowserNavigationTrimming {
			self.builder = trimmingSupport.browserNavigationBuilder
		}
	}

	open func trim() {
		if canTrimViewController {
			_viewController = nil
		}
	}
}
