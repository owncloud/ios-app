//
//  AppExtensionNavigationController.swift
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

@objc(AppExtensionNavigationController)
open class AppExtensionNavigationController: ThemeNavigationController {
	open var dismissalAction: ((_ animated: Bool) -> Void)?

	// MARK: - UserInterfaceContext glue
	static public weak var mainNavigationController : ThemeNavigationController? {
		didSet {
			ThemeStyle.considerAppearanceUpdate()
		}
	}

	// MARK: - Theme change detection
	public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		super.traitCollectionDidChange(previousTraitCollection)

		if self.traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
			ThemeStyle.considerAppearanceUpdate()
		}
	}

	// MARK: - Detect dismissal
	open override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		dismissalAction?(animated)
	}

	// MARK: - Entry point
	override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)

		ThemeStyle.registerDefaultStyles()
		AppExtensionNavigationController.mainNavigationController = self

		setupViewControllers()
	}

	open func setupViewControllers() {
		// Subclass entry point
	}

	@available(*, unavailable)
	required public init?(coder aDecoder: NSCoder) {
		super.init(coder: aDecoder)
	}
}
