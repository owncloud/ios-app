//
//  ClientLocationBarController.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 23.01.23.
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
import ownCloudSDK

extension ThemeCSSSelector {
	static let locationBar = ThemeCSSSelector(rawValue: "locationBar")
}

open class ClientLocationBarController: UIViewController, Themeable {
	public var location: OCLocation
	public var clientContext: ClientContext

	public var seperatorView: ThemeCSSView?
	public var segmentView: SegmentView?

	public init(clientContext: ClientContext, location: OCLocation) {
		self.location = location
		self.clientContext = clientContext

		super.init(nibName: nil, bundle: nil)
	}

	required public init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	open override func loadView() {
		view = ThemeCSSView(withSelectors: [.toolbar, .locationBar])
		view.focusGroupIdentifier = "com.owncloud.location-bar"
	}

	open override func viewDidLoad() {
		super.viewDidLoad()

		seperatorView = ThemeCSSView(withSelectors: [.separator])
		seperatorView?.translatesAutoresizingMaskIntoConstraints = false

		segmentView = SegmentView(with: composeSegments(location: location, in: clientContext), truncationMode: .truncateTail, scrollable: true, limitVerticalSpaceUsage: true)
		segmentView?.translatesAutoresizingMaskIntoConstraints = false

		segmentView?.itemSpacing = 0

		if let segmentView, let seperatorView {
			let seperatorThickness: CGFloat = 0.5

			view.addSubview(segmentView)
			view.addSubview(seperatorView)

			NSLayoutConstraint.activate([
				seperatorView.topAnchor.constraint(equalTo: view.topAnchor),
				seperatorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
				seperatorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
				seperatorView.heightAnchor.constraint(equalToConstant: seperatorThickness),

				segmentView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 10),
				segmentView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -10),
				segmentView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 9 + seperatorThickness), // + 1 for the seperatorView
				segmentView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10)
			])
		}
	}

	var _themeRegistered: Bool = false
	open override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		if !_themeRegistered {
			_themeRegistered = true
			Theme.shared.register(client: self, applyImmediately: true)
		}
	}

	func composeSegments(location: OCLocation, in clientContext: ClientContext) -> [SegmentViewItem] {
		return OCLocation.composeSegments(breadcrumbs: location.breadcrumbs(in: clientContext), in: clientContext, segmentConfigurator: { breadcrumb, segment in
			// Make breadcrumbs tappable using the provided action's .actionBlock
			if breadcrumb.actionBlock != nil {
				segment.gestureRecognizers = [
					ActionTapGestureRecognizer(action: { [weak self] _ in
						if let clientContext = self?.clientContext {
							breadcrumb.run(options: [.clientContext : clientContext])
						}
					})
				]
				segment.isAccessibilityElement = true
				segment.accessibilityTraits = .button
			}
		})
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		seperatorView?.apply(css: collection.css, properties: [.fill])

		if let backgroundFillColor = collection.css.getColor(.fill, for: view) {
			segmentView?.scrollViewOverlayGradientColor = backgroundFillColor.cgColor
		}
	}
}
