//
//  EmbeddingViewController.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 06.12.22.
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

public protocol CustomViewControllerEmbedding: EmbeddingViewController {
	func constraintsForEmbedding(contentView: UIView) -> [NSLayoutConstraint]
}

open class EmbeddingViewController: UIViewController, Themeable {

	// MARK: - Content View Controller handling
	private var contentViewControllerConstraints : [NSLayoutConstraint]? {
		willSet {
			if let contentViewControllerConstraints = contentViewControllerConstraints {
				NSLayoutConstraint.deactivate(contentViewControllerConstraints)
			}
		}
		didSet {
			if let contentViewControllerConstraints = contentViewControllerConstraints {
				NSLayoutConstraint.activate(contentViewControllerConstraints)
			}
		}
	}

	open func constraintsForEmbedding(contentViewController: UIViewController) -> [NSLayoutConstraint] {
		if let customEmbedder = self as? CustomViewControllerEmbedding {
			return customEmbedder.constraintsForEmbedding(contentView: contentViewController.view)
		} else {
			return view.embed(toFillWith: contentViewController.view, enclosingAnchors: view.defaultAnchorSet)
		}
	}

	open func addContentViewControllerSubview(_ contentViewControllerView: UIView) {
		view.addSubview(contentViewControllerView)
	}

	@objc open var contentViewController: UIViewController? {
		willSet {
			contentViewController?.willMove(toParent: nil)
			contentViewController?.view.removeFromSuperview()
			contentViewController?.removeFromParent()

			contentViewControllerConstraints = nil
		}
		didSet {
			if let contentViewController, let contentViewControllerView = contentViewController.view {
				addChild(contentViewController)
				addContentViewControllerSubview(contentViewControllerView)
				contentViewControllerView.translatesAutoresizingMaskIntoConstraints = false
				contentViewControllerConstraints = constraintsForEmbedding(contentViewController: contentViewController)
				contentViewController.didMove(toParent: self)
			}
		}
	}

	// MARK: - Themeing
	private var themeRegistered = false
	open override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		if !themeRegistered {
			Theme.shared.register(client: self, applyImmediately: true)
			themeRegistered = true
		}
	}

	open func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		overrideUserInterfaceStyle = collection.css.getUserInterfaceStyle()
	}
}
