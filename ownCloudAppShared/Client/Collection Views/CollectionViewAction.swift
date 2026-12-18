//
//  CollectionViewAction.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 24.11.22.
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

public class CollectionViewAction: NSObject {
	public enum Kind {
		case select(animated: Bool, scrollPosition: UICollectionView.ScrollPosition)
		case highlight(animated: Bool, scrollPosition: UICollectionView.ScrollPosition)
		case unhighlightAll(animated: Bool)
		case expand(animated: Bool)
	}

	public var kind: Kind
	public var itemReference: CollectionViewController.ItemRef?
	public var itemReferences: [CollectionViewController.ItemRef]?

	public init(kind: Kind, itemReference: CollectionViewController.ItemRef? = nil) {
		self.kind = kind
		self.itemReference = itemReference
	}

	convenience public init?(kind: Kind, itemReferences: [CollectionViewController.ItemRef]) {
		guard itemReferences.count > 0, let itemReference = itemReferences.first else { return nil }

		self.init(kind: kind, itemReference: itemReference)
		self.itemReferences = itemReferences
	}

	public func apply(on viewController: CollectionViewController, completion: (() -> Void)?) -> Bool {
		if let itemReferences {
			for itemRef in itemReferences {
				if apply(on: viewController, for: itemRef, completion: completion) {
					return true
				}
			}

			return false
		}

		return apply(on: viewController, for: itemReference, completion: completion)
	}

	func apply(on viewController: CollectionViewController, for itemRef: CollectionViewController.ItemRef?, completion: (() -> Void)?) -> Bool {
		guard let collectionView = viewController.collectionView else {
			return false
		}

		if let itemRef, let indexPath = viewController.collectionViewDataSource?.indexPath(for: itemRef) {
			switch kind {
				case .select(animated: let animated, scrollPosition: let scrollPosition):
					viewController.performDataSourceUpdate { updateDone in
						if viewController.collectionView(collectionView, shouldSelectItemAt: indexPath) {
							collectionView.selectItem(at: indexPath, animated: animated, scrollPosition: scrollPosition)
							viewController.collectionView(collectionView, didSelectItemAt: indexPath)
						}

						completion?()
						updateDone()
					}
					return true

				case .highlight(animated: let animated, scrollPosition: let scrollPosition):
					viewController.performDataSourceUpdate { updateDone in
						if viewController.collectionView(collectionView, shouldSelectItemAt: indexPath) {
							collectionView.selectItem(at: indexPath, animated: animated, scrollPosition: scrollPosition)
							// viewController.recordSelection(ofItemAt: indexPath, operation: .replace)
						}

						completion?()
						updateDone()
					}
					return true

				case .expand(animated: let animated):
					let (_, sectionID) = viewController.unwrap(itemRef)

					viewController.performDataSourceUpdate { updateDone in
						if let datasource = viewController.collectionViewDataSource, let sectionID {
							var sectionSnapshot = datasource.snapshot(for: sectionID)
							sectionSnapshot.expand([ itemRef ])
							datasource.apply(sectionSnapshot, to: sectionID, animatingDifferences: animated, completion: {
								completion?()
								updateDone()
							})
						} else {
							completion?()
							updateDone()
						}
					}

					return true

				default: break
			}
		} else {
			switch kind {
				case .unhighlightAll(animated: let animated):
					viewController.performDataSourceUpdate { updateDone in
						if let selectedIndexPaths = collectionView.indexPathsForSelectedItems {
							for selectedIndexPath in selectedIndexPaths {
								collectionView.deselectItem(at: selectedIndexPath, animated: animated)
							}
						}

						completion?()
						updateDone()
					}

					return true

				default: break
			}
		}

		return false
	}
}
