//
//  RecipientSearchScope.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 19.04.23.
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

open class RecipientSearchScope: SearchScope {
	var recipientSearchController: OCRecipientSearchController?
	var item: OCItem

	public typealias RecipientFilter = (OCIdentity) -> Bool

	public init(with context: ClientContext, cellStyle: CollectionViewCellStyle?, item: OCItem, localizedName name: String, localizedPlaceholder placeholder: String? = nil, icon: UIImage? = nil, filter: RecipientFilter? = nil) {
		if let core = context.core {
			recipientSearchController = core.recipientSearchController(for: item)
			recipientSearchController?.minimumSearchTermLength = core.connection.capabilities?.sharingSearchMinLength?.uintValue ?? UInt(OCCapabilities.defaultSharingSearchMinLength)
		}

		self.item = item

		super.init(with: context, cellStyle: cellStyle, localizedName: name, localizedPlaceholder: placeholder, icon: icon)

		tokenizer = SearchTokenizer(scope: self, clientContext: clientContext)

		if let recipientsDataSource = recipientSearchController?.recipientsDataSource {
			if let filter {
				let filteringDatasource = OCDataSourceComposition(sources: [])
				filteringDatasource.addSources([recipientsDataSource])
				filteringDatasource.setFilter({ source, itemRef in
					if let itemRecord = try? source.record(forItemRef: itemRef),
					   let identity = itemRecord.item as? OCIdentity {
						return filter(identity)
					}
					return true
				}, for: recipientsDataSource)
				results = filteringDatasource
			} else {
				results = recipientsDataSource
			}
		}
	}

	open override func updateFor(_ searchElements: [SearchElement]) {
		let searchTerm = searchElements.composedSearchTerm

		recipientSearchController?.searchTerm = searchTerm
	}
}
