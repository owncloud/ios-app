//
//  SearchElement.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 12.08.22.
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

open class SearchElement: NSObject {
	open var text: String
	open var inputComplete: Bool

	open var representedObject: AnyObject?

	required public init(text: String, representedObject: AnyObject? = nil, inputComplete: Bool) {
		self.text = text
		self.inputComplete = inputComplete

		super.init()

		self.representedObject = representedObject
	}
}

open class SearchToken: SearchElement {
	open var icon: UIImage?

	required public init(text: String, icon: UIImage?, representedObject: AnyObject?, inputComplete: Bool) {
		super.init(text: text, representedObject: representedObject, inputComplete: inputComplete)

		self.icon = icon
	}

	required public init(text: String, representedObject: AnyObject? = nil, inputComplete: Bool) {
		fatalError("init(text:representedObject:inputComplete:) has not been implemented")
	}
}

extension SearchToken {
	var uiSearchToken: UISearchToken {
		let token = UISearchToken(icon: icon, text: text)
		token.representedObject = self

		return token
	}
}

extension [SearchElement] {
	var composedSearchTerm: String {
		return compactMap({ element in return element.text }).joined(separator: " ")
	}
}
