//
//  ItemSearchScope.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 25.08.22.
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
import ownCloudApp

// Common base class for query-modifying and custom query search scopes, implementing commonly used tools

open class ItemSearchScope : SearchScope {
	private var sortDescriptorObserver: NSKeyValueObservation?

	public override init(with context: ClientContext, cellStyle: CollectionViewCellStyle?, localizedName name: String, localizedPlaceholder placeholder: String? = nil, icon: UIImage? = nil) {
		super.init(with: context, cellStyle: cellStyle, localizedName: name, localizedPlaceholder: placeholder, icon: icon)

		tokenizer = CustomQuerySearchTokenizer(scope: self, clientContext: context)
		scopeViewController = createScopeViewController()

		sortDescriptorObserver = context.observe(\.sortDescriptor, changeHandler: { [weak self] context, change in
			self?.sortDescriptorChanged(to: context.sortDescriptor)
		})
	}

	deinit {
		sortDescriptorObserver?.invalidate()
	}

	open func sortDescriptorChanged(to sortDescriptor: SortDescriptor?) {
	}

	open var queryCondition: OCQueryCondition?

	open override var isSelected: Bool {
		didSet {
			if !isSelected {
				// Dump queryCondition and results
				queryCondition = nil
				results = nil
			}
		}
	}

	open override func updateFor(_ searchElements: [SearchElement]) {
		if isSelected {
			var queryConditions : [OCQueryCondition] = []

			for searchElement in searchElements {
				if let queryCondition = searchElement.representedObject as? OCQueryCondition {
					queryConditions.append(queryCondition)
				}
			}

			if queryConditions.count > 0 {
				queryCondition = OCQueryCondition.require(queryConditions)
				// Log.debug("Assembled search: \(queryCondition!.composedSearchTerm)")
			} else {
				queryCondition = nil
			}
		}
	}

	open var searchTerm: String? {
		return queryCondition?.composedSearchTerm
	}

	// MARK: - Subclassing points
	open func createScopeViewController() -> (UIViewController & SearchElementUpdating)? {
		return ItemSearchSuggestionsViewController(with: self)
	}

	// MARK: - Saved search support
	// - ItemSearchScope specific
	open var savedSearchScope: OCSavedSearchScope? { return nil }

	// - SearchScope subclassing
	open override var canSaveSearch: Bool {
		return (savedSearchScope != nil) && ((searchTerm?.count ?? 0) > 0)
	}
	open override var savedSearch: AnyObject? {
		if let savedSearchScope = savedSearchScope, let searchTerm = searchTerm {
			return OCSavedSearch(scope: savedSearchScope, location: nil, name: nil, isTemplate: false, searchTerm: searchTerm)
		}

		return nil
	}
	open override var canSaveTemplate: Bool {
		return canSaveSearch
	}
	open override var savedTemplate: AnyObject? {
		if let savedTemplate = savedSearch as? OCSavedSearch {
			savedTemplate.isTemplate = true
			return savedTemplate
		}
		return nil
	}
	open override func canRestore(savedTemplate: AnyObject) -> Bool {
		if let savedSearch = savedTemplate as? OCSavedSearch {
			return savedSearch.scope == savedSearchScope
		}
		return false
	}
	open override func restore(savedTemplate: AnyObject) -> [SearchElement]? {
		if let savedSearch = savedTemplate as? OCSavedSearch,
		   let elements = tokenizer?.parseSearchTerm(savedSearch.searchTerm, cursorOffset: nil, tokens: [], performUpdates: false) {
			return elements
		}

		return nil
	}
}
