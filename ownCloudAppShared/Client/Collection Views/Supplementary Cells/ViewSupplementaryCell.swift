//
//  ViewSupplementaryCell.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 21.02.23.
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

public extension CollectionViewSupplementaryItem.ElementKind {
	static let view = "view"
}

class ViewSupplementaryCell: UICollectionReusableView {
	// MARK: - Content
	var view: UIView? {
		willSet {
			view?.removeFromSuperview()
		}

		didSet {
			if let view {
				embed(toFillWith: view, insets: .zero, enclosingAnchors: safeAreaAnchorSet)
			}
		}
	}

	// MARK: - Prepare for reuse
	override func prepareForReuse() {
		super.prepareForReuse()
		view = nil
	}

	// MARK: - Registration
	static func registerSupplementaryCellProvider() {
		let supplementaryViewElementKinds: [CollectionViewSupplementaryItem.ElementKind] = [ .view ]

		for supplementaryViewElementKind in supplementaryViewElementKinds {
			let viewSupplementaryCellRegistration = UICollectionView.SupplementaryRegistration<ViewSupplementaryCell>(elementKind: supplementaryViewElementKind) { supplementaryView, elementKind, indexPath in
			}

			CollectionViewSupplementaryCellProvider.register(CollectionViewSupplementaryCellProvider(for: supplementaryViewElementKind, with: { collectionView, section, supplementaryItem, indexPath in
				let cellView = collectionView.dequeueConfiguredReusableSupplementary(using: viewSupplementaryCellRegistration, for: indexPath)

				cellView.view = supplementaryItem.content as? UIView

				return cellView
			}))
		}
	}
}

public extension CollectionViewSupplementaryItem {
	static func view(_ view: UIView, pinned: Bool = false, elementKind: CollectionViewSupplementaryItem.ElementKind = .view, alignment: NSRectAlignment = .top) -> CollectionViewSupplementaryItem {
		// Fix UIKit framework warning (logged as "Invalid estimated dimension, must be > 0. NOTE: This will be a hard-assert soon, please update your call site.")
		var estimatedHeight = view.frame.size.height

		if estimatedHeight == 0 {
			// Force layout of view (hoping its height will be > 0 afterwards)
			view.setNeedsLayout()
			view.layoutIfNeeded()
			estimatedHeight = view.frame.size.height
		}

		if estimatedHeight == 0 {
			// If height is still 0, use a minimum height to avoid the warning / assert, but log a warning
			estimatedHeight = 1
			Log.warning("CollectionViewSupplementaryItem.view: estimatedHeight is still 0, using a default value of 1")
		}

	        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(estimatedHeight))
		let supplementaryItem = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: elementKind, alignment: alignment)

		if pinned {
			supplementaryItem.pinToVisibleBounds = true
			supplementaryItem.zIndex = 200
		}

		return CollectionViewSupplementaryItem(supplementaryItem: supplementaryItem, content: view)
	}
}
