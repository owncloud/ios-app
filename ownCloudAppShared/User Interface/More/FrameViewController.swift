//
//  FrameViewController.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 25/07/2018.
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

open class FrameViewController: UIViewController, CardPresentationSizing {

	public var headerView: UIView
	public var footerView: UIView?
	public var viewController: UIViewController

	public var fitsOnScreen : Bool = false {
		didSet {
			if let scrollView = viewController.view as? UIScrollView {
				scrollView.isScrollEnabled = !fitsOnScreen
			}
		}
	}

	public init(header: UIView, footer: UIView? = nil, viewController: UIViewController) {
		self.headerView = header
		self.footerView = footer
		self.viewController = viewController

		super.init(nibName: nil, bundle: nil)
	}

	required public init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	deinit {
		Theme.shared.unregister(client: self)
	}

	open override func viewDidLoad() {
		super.viewDidLoad()

		definesPresentationContext = true

		Theme.shared.register(client: self)

		headerView.translatesAutoresizingMaskIntoConstraints = false

		view.addSubview(headerView)
		NSLayoutConstraint.activate([
			headerView.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor),
			headerView.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor),
			headerView.topAnchor.constraint(equalTo: view.topAnchor)
		])

		var viewControllerBottomConstraint = view.bottomAnchor

		if let footerView = footerView {
			footerView.translatesAutoresizingMaskIntoConstraints = false

			view.addSubview(footerView)
			NSLayoutConstraint.activate([
				footerView.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor),
				footerView.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor),
				footerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
			])

			viewControllerBottomConstraint = footerView.topAnchor
		}

		self.addChild(viewController)
		view.addSubview(viewController.view)
		viewController.didMove(toParent: self)

		viewController.view.translatesAutoresizingMaskIntoConstraints = false

		let bottomConstraint = viewController.view.bottomAnchor.constraint(equalTo: viewControllerBottomConstraint)
		bottomConstraint.priority = UILayoutPriority(rawValue: 999)

		NSLayoutConstraint.activate([
			bottomConstraint,
			viewController.view.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor),
			viewController.view.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor),
			viewController.view.topAnchor.constraint(equalTo: headerView.bottomAnchor)
		])

		self.view.layoutIfNeeded()
	}

	open func cardPresentationSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
		var size : CGSize = CGSize(width: 0, height: 0)

		if self.view != nil {
			let headerSize = headerView.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: .defaultHigh, verticalFittingPriority: .defaultLow)
			var footerSize : CGSize = .zero

			if let footerView = footerView {
				footerSize = footerView.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: .defaultHigh, verticalFittingPriority: .defaultLow)
			}

			size.width = targetSize.width
			size.height = headerSize.height + footerSize.height

			if let scrollView = viewController.view as? UIScrollView {
				size.height += scrollView.contentSize.height
			} else {
				let bodySize = viewController.view.systemLayoutSizeFitting(CGSize(width: targetSize.width, height: targetSize.height-headerSize.height-footerSize.height),
										   withHorizontalFittingPriority: horizontalFittingPriority,
										   verticalFittingPriority: verticalFittingPriority)
				size.height += bodySize.height
			}
		}

		return size
	}

	open override func viewDidLayoutSubviews() {
		if self.view.superview != nil {
			let maxWidth = (self.presentationController as? CardPresentationController)?.maxWidth ?? UIView.layoutFittingExpandedSize.width

			self.preferredContentSize = cardPresentationSizeFitting(CGSize(width: maxWidth, height: UIView.layoutFittingExpandedSize.height), withHorizontalFittingPriority: .required, verticalFittingPriority: .defaultHigh)
		}

		super.viewDidLayoutSubviews()
	}
}

extension FrameViewController: Themeable {
	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		self.headerView.backgroundColor = collection.css.getColor(.fill, for: self.headerView)
		self.view.backgroundColor = collection.css.getColor(.fill, selectors: [.table], for: self.view)
	}
}
