//
//  ThemeNavigationViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 11.04.18.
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

import UIKit

public protocol CustomStatusBarViewControllerProtocol : AnyObject {
	func statusBarStyle() -> UIStatusBarStyle
}

open class ThemeNavigationController: UINavigationController, Themeable {
	public enum ThemeNavigationControllerStyle {
		case regular
		case splitViewContent
	}

	public var style: ThemeNavigationControllerStyle = .regular {
		didSet {
			applyThemeCollection(theme: Theme.shared, collection: Theme.shared.activeCollection, event: .initial)
		}
	}

	override open var preferredStatusBarStyle : UIStatusBarStyle {
		if let object = self.viewControllers.last, self.presentedViewController == nil, let loginViewController = object as? CustomStatusBarViewControllerProtocol {
			return loginViewController.statusBarStyle()
		}

		return Theme.shared.activeCollection.css.getStatusBarStyle(for: self) ?? .default
	}

	open override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
		if let viewController = viewControllers.last {
			return viewController.supportedInterfaceOrientations
		}

		return super.supportedInterfaceOrientations
	}

	open override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
		if let viewController = viewControllers.last {
			return viewController.preferredInterfaceOrientationForPresentation
		}

		return super.preferredInterfaceOrientationForPresentation
	}

	open override var childForStatusBarStyle: UIViewController? {
		return nil
	}

	override open func viewDidLoad() {
		super.viewDidLoad()
		applyThemeCollection(theme: Theme.shared, collection: Theme.shared.activeCollection, event: .initial)
	}

	open override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)

		Theme.shared.register(client: self, applyImmediately: true)
	}

	open var popLastHandler : ((UIViewController?) -> Bool)?

	open override func popViewController(animated: Bool) -> UIViewController? {
		if let popLastHandler = popLastHandler {
			let viewControllerToPop = self.viewControllers.count > 1 ? self.viewControllers[self.viewControllers.count-2] : self.viewControllers.last

			if popLastHandler(viewControllerToPop) {
				return super.popViewController(animated: animated)
			} else {
				// Avoid empty navigation bar bug when returning nil
				self.pushViewController(UIViewController(), animated: false)
				return super.popViewController(animated: false)
			}
		}

		return super.popViewController(animated: animated)
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		self.applyThemeCollection(collection)
		self.toolbar.applyThemeCollection(collection)
		self.view.backgroundColor = .clear

		if event == .update {
			self.setNeedsStatusBarAppearanceUpdate()
		}
	}
}
