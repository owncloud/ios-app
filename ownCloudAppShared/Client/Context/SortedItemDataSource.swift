//
//  SortedItemDataSource.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 15.12.22.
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

open class SortedItemDataSource: OCDataSourceComposition {
	var sortComparatorObserver: NSKeyValueObservation?

	open weak var sortingFollowsContext: ClientContext? {
		willSet {
			sortComparatorObserver?.invalidate()
			sortComparatorObserver = nil
		}

		didSet {
			sortComparatorObserver = sortingFollowsContext?.observe(\.sortDescriptor, options: .initial, changeHandler: { [weak self] context, change in
				if let comparator = context.sortDescriptor?.comparator {
					self?.sortComparator = { (source1, ref1, source2, ref2) in
						if let record1 = try? source1.record(forItemRef: ref1),
						   let record2 = try? source2.record(forItemRef: ref2),
						   let item1 = record1.item as? OCItem,
						   let item2 = record2.item as? OCItem {
							return comparator(item1, item2)
						}

						return .orderedDescending
					}
				}
			})
		}
	}

	public init(itemDataSource: OCDataSource) {
		super.init(sources: [itemDataSource])
	}
}
