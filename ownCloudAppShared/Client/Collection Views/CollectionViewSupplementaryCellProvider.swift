//
//  CollectionViewSupplementaryCellProvider.swift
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

open class CollectionViewSupplementaryCellProvider: NSObject {
	// MARK: - Types
	public typealias CellProvider = (_ collectionView: UICollectionView, _ section: CollectionViewSection?, _ supplementaryItem: CollectionViewSupplementaryItem, _ indexPath: IndexPath) -> UICollectionReusableView

	// MARK: - Global registry
	static var cellProviders : [CollectionViewSupplementaryItem.ElementKind:CollectionViewSupplementaryCellProvider] = [:]

	public static func register(_ cellProvider: CollectionViewSupplementaryCellProvider) {
		cellProviders[cellProvider.elementKind] = cellProvider
	}

	public static func providerFor(_ supplementaryItem: CollectionViewSupplementaryItem) -> CollectionViewSupplementaryCellProvider? {
		return cellProviders[supplementaryItem.elementKind]
	}

	public static func providerFor(_ itemType: CollectionViewSupplementaryItem.ElementKind) -> CollectionViewSupplementaryCellProvider? {
		return cellProviders[itemType]
	}

	// MARK: - Implementation

	var provider : CellProvider
	var elementKind: CollectionViewSupplementaryItem.ElementKind

	public func provideCell(for collectionView: UICollectionView, section: CollectionViewSection?, supplementaryItem: CollectionViewSupplementaryItem, indexPath: IndexPath) -> UICollectionReusableView {
		// Ask provider to provide cell and return it
		return provider(collectionView, section, supplementaryItem, indexPath)
	}

	public init(for elementKind : CollectionViewSupplementaryItem.ElementKind, with cellProvider: @escaping CellProvider) {
		self.provider = cellProvider
		self.elementKind = elementKind

		super.init()
	}

}
