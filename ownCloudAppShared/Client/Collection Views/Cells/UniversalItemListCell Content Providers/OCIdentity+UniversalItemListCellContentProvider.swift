//
//  OCIdentity+UniversalItemListCellContentProvider.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 18.04.23.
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

extension OCIdentity: UniversalItemListCellContentProvider {
	public func provideContent(for cell: UniversalItemListCell, context: ClientContext?, configuration: CollectionViewCellConfiguration?, updateContent: @escaping UniversalItemListCell.ContentUpdater) {
		let content = UniversalItemListCell.Content(with: self)

		// Icon
		if let user {
			let avatarRequest = OCResourceRequestAvatar(for: user, maximumSize: OCAvatar.defaultSize, scale: 0, waitForConnectivity: false)
			content.icon = .resource(request: avatarRequest)
		}

		if group != nil, let groupIcon = OCSymbol.icon(forSymbolName: "person.3.fill") {
			content.icon = .icon(image: groupIcon)
		}

		// Title
		if let title = displayName ?? searchResultName {
			content.title = .text(title)
		}

		// Details
		var detailText: String?

		if let user {
			if let displayName = user.displayName {
				content.title = .text(displayName)
			}
			detailText = user.userName ?? OCLocalizedString("User", nil)
		}

		if group != nil {
			detailText = OCLocalizedString("Group", nil)
		}

		if let detailText {
			content.details = [
				.detailText(detailText)
			]
		}

		_ = updateContent(content)
	}
}

extension OCIdentity {
	static func registerUniversalCellProvider() {
		let identityCellRegistration = UICollectionView.CellRegistration<UniversalItemListCell, CollectionViewController.ItemRef> { (cell, indexPath, collectionItemRef) in
			collectionItemRef.ocCellConfiguration?.configureCell(for: collectionItemRef, with: { itemRecord, item, cellConfiguration in
				if let identity = OCDataRenderer.default.renderItem(item, asType: .identity, error: nil, withOptions: nil) as? OCIdentity {
					cell.fill(from: identity, context: cellConfiguration.clientContext, configuration: cellConfiguration)
				}
			})
		}

		CollectionViewCellProvider.register(CollectionViewCellProvider(for: .identity, with: { collectionView, cellConfiguration, itemRecord, itemRef, indexPath in
			return collectionView.dequeueConfiguredReusableCell(using: identityCellRegistration, for: indexPath, item: itemRef)
		}))
	}
}
