//
//  SearchScopeDescriptor.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 29.11.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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

public struct SearchScopeDescriptor {
	public var identifier: SearchScope.Identifier

	public var localizedName: String
	public var localizedDescription: String?
	public var icon: UIImage?

	public var searchableContent: OCKQLSearchedContent

	public var scopeCreator: (_ clientContext: ClientContext, _ cellStyle: CollectionViewCellStyle?, _ descriptor: SearchScopeDescriptor) -> SearchScope?

	public func createSearchScope(_ clientContext: ClientContext, _ cellStyle: CollectionViewCellStyle?) -> SearchScope? {
		return self.scopeCreator(clientContext, cellStyle, self)
	}
}

public extension SearchScopeDescriptor {
	static var all: [SearchScopeDescriptor] {
		return [
			.folder,
			.tree,
			.drive,
			.account,
			.server
		]
	}
}
