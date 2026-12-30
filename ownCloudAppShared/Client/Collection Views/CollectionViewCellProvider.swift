//
//  CollectionViewCellProvider.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 08.04.22.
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

public class CollectionViewCellProvider: NSObject {
	// MARK: - Types
	public typealias CellProvider = (_ collectionView: UICollectionView, _ cellConfiguration: CollectionViewCellConfiguration?, _ itemRecord: OCDataItemRecord, _ collectionItemRef: CollectionViewController.ItemRef, _ indexPath: IndexPath) -> UICollectionViewCell

	// MARK: - Global registry
	static var cellProviders : [OCDataItemType:CollectionViewCellProvider] = [:]

	public static func register(_ cellProvider: CollectionViewCellProvider) {
		cellProviders[cellProvider.dataItemType] = cellProvider
	}

	public static func providerFor(_ itemRecord: OCDataItemRecord) -> CollectionViewCellProvider? {
		return cellProviders[itemRecord.type]
	}

	public static func providerFor(_ itemType: OCDataItemType) -> CollectionViewCellProvider? {
		return cellProviders[itemType]
	}

	// MARK: - Implementation

	var provider : CellProvider
	var dataItemType : OCDataItemType

	public func provideCell(for collectionView: UICollectionView, cellConfiguration: CollectionViewCellConfiguration?, itemRecord: OCDataItemRecord, collectionItemRef: CollectionViewController.ItemRef, indexPath: IndexPath) -> UICollectionViewCell {
		// Save any existing cell configuration
		let previousCellConfiguration = collectionItemRef.ocCellConfiguration

		// Set cell configuration
		collectionItemRef.ocCellConfiguration = cellConfiguration

		// Ask provider to provide cell
		let cell = provider(collectionView, cellConfiguration, itemRecord, collectionItemRef, indexPath)

		// Restore previously existing cell configuration
		collectionItemRef.ocCellConfiguration = previousCellConfiguration

		return cell
	}

	public init(for type : OCDataItemType, with cellProvider: @escaping CellProvider) {
		provider = cellProvider
		dataItemType = type

		super.init()
	}
}
