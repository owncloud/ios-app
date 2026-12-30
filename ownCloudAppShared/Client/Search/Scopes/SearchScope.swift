//
//  SearchScope.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 22.06.22.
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

open class SearchScope: NSObject, SearchElementUpdating {
	public typealias Identifier = String
	open class var descriptor: SearchScopeDescriptor? { return nil }

	public var localizedName : String
	public var localizedPlaceholder: String?
	public var icon : UIImage?

	@objc public dynamic var results: OCDataSource?
	@objc public dynamic var resultsCellStyle: CollectionViewCellStyle?

	public var isSelected: Bool = false

	public weak var searchViewController: SearchViewController?
	public var clientContext: ClientContext

	public var tokenizer: SearchTokenizer? // a search tokenizer must be set by subclasses in init()
	public var scopeViewController: (UIViewController & SearchElementUpdating)?

	public init(with context: ClientContext, cellStyle: CollectionViewCellStyle?, localizedName name: String, localizedPlaceholder placeholder: String? = nil, icon: UIImage? = nil) {
		clientContext = context
		localizedName = name

		super.init()

		resultsCellStyle = cellStyle
		self.localizedPlaceholder = placeholder
		self.icon = icon
	}

	open func updateFor(_ searchElements: [SearchElement]) {
	}

	// Content search
	open var searchableContent: OCKQLSearchedContent {
		return .itemName
	}
	open var searchedContent: OCKQLSearchedContent = .itemName

	// Save and restore searches
	open var canSaveSearch: Bool {
		// subclasses should return true if the scope can save the current search
		return false
	}

	open var savedSearch: AnyObject? {
		// subclasses should return an serializable object that can be used to restore the search if the scope can save the current search
		return nil
	}

	open var canSaveTemplate: Bool {
		// subclasses should return true if the scope can save the current search as template
		return false
	}

	open var savedTemplate: AnyObject? {
		// subclasses should return an serializable object that can be used to restore the search if the scope can save the current search as template
		return nil
	}

	open func canRestore(savedTemplate: AnyObject) -> Bool {
		// subclasses should return true if they can restore a saved template from the provided savedSearch object
		return false
	}

	open func restore(savedTemplate: AnyObject) -> [SearchElement]? {
		// subclasses should convert the saved template into search elements that can be used to popuplate f.ex. UISearchTextField
		return nil
	}
}

// MARK: - Convenience methods
extension SearchScope {
	static public func recipientSearch(with context: ClientContext, cellStyle: CollectionViewCellStyle, item: OCItem, localizedName: String, filter: RecipientSearchScope.RecipientFilter? = nil) -> SearchScope {
		return RecipientSearchScope(with: context, cellStyle: cellStyle, item: item, localizedName: localizedName, localizedPlaceholder: OCLocalizedString("Search for users or groups", nil), icon: OCSymbol.icon(forSymbolName: "person.circle"), filter: filter)
	}
}
