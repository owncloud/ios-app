//
//  AccountControllerSpacesViewController.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 29.11.22.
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
import ownCloudSDK

class AccountControllerSpacesViewController: CollectionViewController, ViewControllerPusher {
	var spacesSection: CollectionViewSection
	var noSpacesCondition: DataSourceCondition?

	var canManageSpaces: Bool {
		if let userPermissions = clientContext?.core?.connection.loggedInUser?.permissions {
			return userPermissions.canCreateSpaces
		}
		return false
	}

	var spacesDataSource: OCDataSourceComposition = OCDataSourceComposition(sources: [])

	var accountStatusConsumer: AccountConnectionConsumer?

	init(with context: ClientContext) {
		let gridContext = ClientContext(with: context)

		gridContext.postInitializationModifier = { (owner, context) in
			context.viewControllerPusher = owner as? ViewControllerPusher
		}

		spacesSection = CollectionViewSection(identifier: "spaces", dataSource: spacesDataSource, cellStyle: Self.cellStyle(for: .current, listView: Self.listView), cellLayout: Self.cellLayout(for: .current, listView: Self.listView))
		_actualListView = Self.listView

		super.init(context: gridContext, sections: [ spacesSection ], useStackViewRoot: true, hierarchic: false)

		self.revoke(in: gridContext, when: [ .connectionClosed ])

		navigationItem.title = OCLocalizedString("Spaces", nil)

		let noSpacesMessage = ComposedMessageView(elements: [
			.image(OCSymbol.icon(forSymbolName: "square.grid.2x2")!, size: CGSize(width: 64, height: 48), alignment: .centered),
			.title(OCLocalizedString("No spaces", nil), alignment: .centered)
		])

		noSpacesCondition = DataSourceCondition(.empty, with: spacesDataSource, initial: true, action: { [weak self] condition in
			let coverView = (condition.fulfilled == true) ? noSpacesMessage : nil
			self?.setCoverView(coverView, layout: .top)
		})

		if let projectDrivesDataSource = context.core?.projectDrivesDataSource {
			spacesDataSource.addSources([ projectDrivesDataSource ])
		}

		// Start observing connection state to update space management options dynamically
		accountStatusConsumer = AccountConnectionConsumer(owner: self, statusObserver: self)
		if let accountStatusConsumer {
			context.accountConnection?.add(consumer: accountStatusConsumer)
		}

		updateSpaceManagementOptions() // initial update of space management options

		// Disable dragging of items, so keyboard control does
		// not include "Drag Item" in the accessibility actions
		// invoked with Tab + Z
		defer { // needed so dragInteractionEnabled.didSet is called despite being set in the initializer
			dragInteractionEnabled = false
		}
	}

	deinit {
		// Add observer of connection state
		if let accountStatusConsumer {
			clientContext?.accountConnection?.remove(consumer: accountStatusConsumer)
		}
	}

	var presentedInLocationPicker: Bool {
		var viewController: UIViewController? = self

		while viewController != nil {
			viewController = viewController?.parent
			if viewController is ClientLocationPickerViewController { return true }
		}

		return false
	}

	func updateSpaceManagementOptions() {
		var menuItems: [UIMenuElement]

		let switchLayoutItem = UIDeferredMenuElement.uncached({ [weak self] completion in
			// List/Grid
			if let self {
				completion([
					UIAction(title: self.listView ? OCLocalizedString("Grid",nil) : OCLocalizedString("List", nil),
						 image: OCSymbol.icon(forSymbolName: self.listView ? "square.grid.2x2" : "list.bullet"),
						 handler: { _ in
							self.listView = !self.listView
						 })
				])
			}
		})

		if canManageSpaces {
			menuItems = [
				// Create space
				UIAction(title: OCLocalizedString("Create space",nil), image: OCSymbol.icon(forSymbolName: "plus"), handler: { [weak clientContext] _ in
					OCDrive.create(with: clientContext)
				}),

				// List/Grid
				switchLayoutItem,

				// Show/Hide disabled spaces
				UIDeferredMenuElement.uncached({ [weak self] completion in
					if let self {
						completion(self.presentedInLocationPicker ? [
							// No "Hide disabled spaces" option when in location picker
						] : [
							UIAction(title: self.showDisabledSpaces ? OCLocalizedString("Hide disabled spaces",nil) : OCLocalizedString("Show disabled spaces", nil),
								 image: OCSymbol.icon(forSymbolName: self.showDisabledSpaces ? "eye.slash" : "eye"),
								 handler: { _ in
									 self.showDisabledSpaces = !self.showDisabledSpaces
								 })
						])
					}
				})
			]
		} else {
			menuItems = [
				// List/Grid
				switchLayoutItem
			]
		}

		if menuItems.count > 0 {
			let spaceActionsButton = UIBarButtonItem(image: UIImage(named: "more-dots"), style: .plain, target: nil, action: nil)
			spaceActionsButton.accessibilityIdentifier = "client.space-actions"
			spaceActionsButton.accessibilityLabel = OCLocalizedString("Space Actions", nil)
			spaceActionsButton.menu = UIMenu(title: "", children: menuItems)
			navigationItem.navigationContent.add(items: [NavigationContentItem(identifier: "spaces-actions", area: .right, priority: .high, position: .leading, items: [spaceActionsButton])])
		} else {
			navigationItem.navigationContent.remove(itemsWithIdentifier: "spaces-actions")
		}
	}

	static var listView: Bool {
		set {
			OCAppIdentity.shared.userDefaults?.set(newValue ? "list" : "grid", forKey: "spaces-view")
		}
		get {
			return OCAppIdentity.shared.userDefaults?.string(forKey: "spaces-view") == "list"
		}
	}

	private var _actualListView: Bool
	var listView: Bool {
		get {
			return _actualListView
		}

		set {
			_actualListView = newValue
			Self.listView = newValue
			OnMainThread {
				self.spacesSection.cellStyle = Self.cellStyle(for: .current, listView:newValue)
				self.spacesSection.cellLayout = Self.cellLayout(for: .current, listView:newValue)
			}
		}
	}

	static func cellStyle(for traitCollection: UITraitCollection, listView: Bool) -> CollectionViewCellStyle {
		if listView {
			return .init(with: .tableCell)
		}
		return .init(with: .gridCell)
	}

	static func cellLayout(for traitCollection: UITraitCollection, listView: Bool) -> CollectionViewSection.CellLayout {
		if listView {
			return .list(appearance: .plain, contentInsets: NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
		}

		return .fillingGrid(minimumWidth: 260, maximumWidth: 300, computeHeight: { width in
			return floor(width * 3 / 4)
		}, cellSpacing: NSDirectionalEdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 10), sectionInsets: NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5), center: true)
	}

	override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		super.traitCollectionDidChange(previousTraitCollection)

		OnMainThread {
			self.spacesSection.cellLayout = Self.cellLayout(for: self.traitCollection, listView: self.listView)
		}
	}

	required public init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	func pushViewController(context: ClientContext?, provider: (ClientContext) -> UIViewController?, push: Bool, animated: Bool) -> UIViewController? {
		var viewController: UIViewController?

		if let context {
			viewController = provider(context)
		}

		if push, let viewController {
			navigationController?.pushViewController(viewController, animated: animated)
		}

		return viewController
	}

	var showDisabledSpaces: Bool = false {
		didSet {
			if let disabledDrivesDataSource = clientContext?.core?.disabledDrivesDataSource {
				if showDisabledSpaces {
					if !spacesDataSource.sources.contains(disabledDrivesDataSource) {
						spacesDataSource.addSources([disabledDrivesDataSource])
					}
				} else {
					spacesDataSource.removeSources([disabledDrivesDataSource])
				}
			}
		}
	}
}

extension AccountControllerSpacesViewController: AccountConnectionStatusObserver {
	func account(connection: AccountConnection, changedStatusTo: AccountConnection.Status, initial: Bool) {
		OnMainThread {
			self.updateSpaceManagementOptions()
		}
	}
}
