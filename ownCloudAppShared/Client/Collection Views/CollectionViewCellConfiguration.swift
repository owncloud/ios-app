//
//  CollectionViewCellConfiguration.swift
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

open class CollectionViewCellStyle: NSObject {
	public enum StyleType {
		case header
		case footer
		case tableCell
		case tableLine
		case gridCell
		case gridCellLowDetail
		case gridCellNoDetail
		case fillSpace
		case sideBar

		var isGrid: Bool {
			return (self == .gridCell) || (self == .gridCellLowDetail) || (self == .gridCellNoDetail)
		}
	}

	public struct StyleOptionKey : Hashable {
		var rawValue: String
	}

	public var type: StyleType
	public var options: [StyleOptionKey : Any] = [:]

	public init(with type: StyleType) {
		self.type = type
		super.init()
	}

	public typealias Modifier = (CollectionViewCellStyle) -> Void

	public convenience init(from style: CollectionViewCellStyle, changing: Modifier) {
		self.init(with: style.type)

		self.options = style.options

		changing(self)
	}
}

public class CollectionViewCellConfiguration: NSObject {
	public weak var core: OCCore?
	public weak var source: OCDataSource?

	public var collectionItemRef: CollectionViewController.ItemRef?
	public var record: OCDataItemRecord?

	public weak var hostViewController: CollectionViewController?
	public weak var clientContext: ClientContext?

	public var style: CollectionViewCellStyle

	public var highlight: Bool = false

	public init(source: OCDataSource? = nil, core: OCCore? = nil, collectionItemRef: CollectionViewController.ItemRef? = nil, record: OCDataItemRecord? = nil, hostViewController: CollectionViewController?, style: CollectionViewCellStyle = .init(with: .tableCell), highlight: Bool = false, clientContext: ClientContext? = nil) {
		self.style = style
		self.highlight = highlight

		super.init()

		self.source = source
		self.core = core
		self.collectionItemRef = collectionItemRef
		self.record = record
		self.hostViewController = hostViewController
		self.clientContext = clientContext
	}

	public func configureCell(for collectionItemRef: CollectionViewController.ItemRef, with configurer: (_ itemRecord: OCDataItemRecord, _ item: OCDataItem, _ cellConfiguration: CollectionViewCellConfiguration) -> Void) {
		var itemRecord = record

		if itemRecord == nil {
			if let collectionViewController = hostViewController {
				let (itemRef, _) = collectionViewController.unwrap(collectionItemRef)

				if let retrievedItemRecord = try? source?.record(forItemRef: itemRef) {
					itemRecord = retrievedItemRecord
				}
			}
		}

		if let itemRecord = itemRecord {
			if let item = itemRecord.item {
				configurer(itemRecord, item, self)
			} else {
				// Request reconfiguration of cell
				itemRecord.retrieveItem(completionHandler: { error, itemRecord in
					if let collectionViewController = self.hostViewController {
						collectionViewController.performDataSourceUpdate { updateDone in
							collectionViewController.collectionViewDataSource.requestReconfigurationOfItems([collectionItemRef])
							updateDone()
						}
					}
				})
			}
		}
	}
}

public extension NSObject {
	private static let associatedKeyCellConfiguration = malloc(1)!

	var ocCellConfiguration : CollectionViewCellConfiguration? {
		set {
			objc_setAssociatedObject(self, NSObject.associatedKeyCellConfiguration, newValue, .OBJC_ASSOCIATION_RETAIN)
		}

		get {
			return objc_getAssociatedObject(self, NSObject.associatedKeyCellConfiguration) as? CollectionViewCellConfiguration
		}
	}
}
