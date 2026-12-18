//
//  SingleFolderSearchScope.swift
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

// Search scope that modifies an existing OCQuery so that it only returns matching results
// Used for folder-only search

open class QueryModifyingSearchScope : ItemSearchScope {
	public override var isSelected: Bool {
		didSet {
			if let query = clientContext.query {
				if isSelected {
					// Modify existing query provided via clientContext
					results = query.queryResultsDataSource
				}
			}
		}
	}

	open override var queryCondition: OCQueryCondition? {
		didSet {
			let queryCondition = queryCondition

			if let query = clientContext.query {
				if queryCondition != nil {
					let filterHandler: OCQueryFilterHandler = { (_, _, item) -> Bool in
						if let item = item, let queryCondition = queryCondition {
							return queryCondition.fulfilled(by: item)
						}
						return false
					}

					if let filter = query.filter(withIdentifier: "text-search") {
						query.updateFilter(filter, applyChanges: { filterToChange in
							(filterToChange as? OCQueryFilter)?.filterHandler = filterHandler
						})
					} else {
						query.addFilter(OCQueryFilter(handler: filterHandler), withIdentifier: "text-search")
					}
				} else {
					if let filter = query.filter(withIdentifier: "text-search") {
						query.removeFilter(filter)
					}
				}
			}
		}
	}
}

// Subclass
open class SingleFolderSearchScope : QueryModifyingSearchScope {
	open override class var descriptor: SearchScopeDescriptor {
		return SearchScopeDescriptor(identifier: "folder", localizedName: OCLocalizedString("Folder", nil), localizedDescription: OCLocalizedString("Searches the current folder ONLY.", nil), icon: OCSymbol.icon(forSymbolName: "folder"), searchableContent: .itemName, scopeCreator: { (clientContext, cellStyle, descriptor) in
			if clientContext.query?.queryLocation != nil {
				return SingleFolderSearchScope(with: clientContext, cellStyle: nil, localizedName: descriptor.localizedName, localizedPlaceholder: OCLocalizedString("Search folder", nil), icon: descriptor.icon)
			}
			return nil
		})
	}

	open override var savedSearchScope: OCSavedSearchScope? {
		return .folder
	}
	open override var canSaveSearch: Bool {
		return true
	}
	open override var canSaveTemplate: Bool {
		return super.canSaveSearch
	}

	open override var savedSearch: AnyObject? {
		if let savedSearch = super.savedSearch as? OCSavedSearch {
			savedSearch.location = clientContext.query?.queryLocation
			return savedSearch
		}
		return nil
	}

	open override var savedTemplate: AnyObject? {
		if let savedTemplate = super.savedSearch as? OCSavedSearch {
			savedTemplate.location = clientContext.query?.queryLocation
			savedTemplate.isTemplate = true
			return savedTemplate
		}
		return nil
	}
}

public extension SearchScopeDescriptor {
	static var folder = SingleFolderSearchScope.descriptor
}
