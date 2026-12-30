//
//  ThemeableCollectionViewListCell.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 27.05.22.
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

open class ThemeableCollectionViewListCell: UICollectionViewListCell, Themeable {
	private var themeRegistered : Bool = false
	public var updateColors : Bool = true

	override init(frame: CGRect) {
		super.init(frame: frame)
	}

	required public init?(coder aDecoder: NSCoder) {
		super.init(coder: aDecoder)
	}

	deinit {
		if themeRegistered {
			Theme.shared.unregister(client: self)
		}
	}

	open override func didMoveToWindow() {
		super.didMoveToWindow()

		if !themeRegistered, window != nil {
			// Postpone registration with theme until we actually need to. Makes sure self.applyThemeCollection() can take all properties into account
			automaticallyUpdatesBackgroundConfiguration = false
			automaticallyUpdatesContentConfiguration = false
			Theme.shared.register(client: self, applyImmediately: true)
			themeRegistered = true
		}
	}

	public var configuredConstraints : [NSLayoutConstraint]? {
		willSet {
			if let configuredConstraints = configuredConstraints {
				NSLayoutConstraint.deactivate(configuredConstraints)
			}
		}
		didSet {
			if let configuredConstraints = configuredConstraints {
				NSLayoutConstraint.activate(configuredConstraints)
			}
		}
	}

	open override func updateConfiguration(using state: UICellConfigurationState) {
		super.updateConfiguration(using: state)
		self.applyThemeCollection(Theme.shared.activeCollection, cellState: state)
	}

	open func applyThemeCollectionToCellContents(theme: Theme, collection: ThemeCollection, state: ThemeItemState) {
	}

	open func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		self.applyThemeCollection(collection, cellState: configurationState)

		self.applyThemeCollectionToCellContents(theme: theme, collection: collection, state: ThemeItemState(selected: self.isSelected))
	}

	var hostingCollectionView: UICollectionView? {
		var superView: UIView? = self.superview

		while superView != nil && !(superView is UICollectionView) {
			superView = superView?.superview
		}

		return superView as? UICollectionView
	}
}
