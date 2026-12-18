//
//  ClientSharedByMeViewController.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 06.01.23.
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

class ClientSharedByMeViewController: CollectionViewController {
	var hasByMeSection: Bool
	var sharedByMeSection: CollectionViewSection?

	var hasByLinkSection: Bool
	var sharedByLinkSection: CollectionViewSection?

	var noItemsCondition: DataSourceCondition?

	init(context inContext: ClientContext?, byMe: Bool = false, byLink: Bool = false) {
		hasByMeSection = byMe
		hasByLinkSection = byLink
		let context = ClientContext(with: inContext, modifier: { context in
			context.viewControllerPusher = nil
		})
		super.init(context: context, sections: nil, useStackViewRoot: true)
		revoke(in: inContext, when: [ .connectionClosed ])
		navigationItem.titleLabelText = (byMe && !byLink) ? OCLocalizedString("Shared with others", nil) : ((!byMe && byLink) ? OCLocalizedString("Shared by link", nil) : OCLocalizedString("Shared", nil))
	}

	required public init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	var noShareMessage: ComposedMessageView?
	var connectionStatusObservation: NSKeyValueObservation?

	override func viewDidLoad() {
		super.viewDidLoad()

		// Disable dragging of items, so keyboard control does
		// not include "Drag Item" in the accessibility actions
		// invoked with Tab + Z
		dragInteractionEnabled = false

		func buildSection(identifier: CollectionViewSection.SectionIdentifier, titled title: String, contentDataSource: OCDataSource) -> CollectionViewSection {
			let section = CollectionViewSection(identifier: identifier, dataSource: contentDataSource, cellStyle: .init(with: .tableCell), cellLayout: .list(appearance: .plain, contentInsets: NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 20, trailing: 0)), clientContext: clientContext)
			section.hideIfEmptyDataSource = contentDataSource
			section.hidden = true

			return section
		}

		func addNoItemsCondition(imageName: String, title: String, datasource: OCDataSource) {
			noShareMessage = ComposedMessageView(elements: [
				.image(OCSymbol.icon(forSymbolName: imageName)!, size: CGSize(width: 64, height: 48), alignment: .centered),
				.title(title, alignment: .centered)
			])

			noItemsCondition = DataSourceCondition(.empty, with: datasource, initial: true, action: { [weak self] condition in
				self?.updateCoverMessage()
			})
		}

		var sectionsToAdd: [CollectionViewSection] = []

		if hasByMeSection, let byMeDataSource = clientContext?.core?.sharedByMeGroupedDataSource {
			sharedByMeSection = buildSection(identifier: "byMe", titled: OCLocalizedString("Shared with others", nil), contentDataSource: byMeDataSource)
			sectionsToAdd.append(sharedByMeSection!)

			addNoItemsCondition(imageName: "arrowshape.turn.up.right", title: OCLocalizedString("No items shared by you", nil), datasource: byMeDataSource)
		}

		if hasByLinkSection, let byLinkDataSource = clientContext?.core?.sharedByLinkDataSource {
			sharedByLinkSection = buildSection(identifier: "byLink", titled: OCLocalizedString("Shared by link", nil), contentDataSource: byLinkDataSource)
			sectionsToAdd.append(sharedByLinkSection!)

			addNoItemsCondition(imageName: "link", title: OCLocalizedString("No items shared by link", nil), datasource: byLinkDataSource)
		}

		add(sections: sectionsToAdd)

		connectionStatusObservation = clientContext?.core?.observe(\OCCore.connectionStatus, options: .initial, changeHandler: { [weak self] core, change in
			OnMainThread {
				self?.updateCoverMessage()
			}
		})
	}

	func updateCoverMessage() {
		var coverView: UIView?

		if clientContext?.core?.connectionStatus != .online {
			let offlineMessage = ComposedMessageView(elements: [
				.image(OCSymbol.icon(forSymbolName: "network")!, size: CGSize(width: 64, height: 48), alignment: .centered),
				.title(OCLocalizedString("Sharing requires an active connection.", nil), alignment: .centered)
			])

			coverView = offlineMessage
		}

		if coverView == nil, noItemsCondition?.fulfilled == true {
			coverView = noShareMessage
		}

		setCoverView(coverView, layout: .top)
	}
}
