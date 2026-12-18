//
//  AppStateActionRevealItem.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 14.02.23.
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

public class AppStateActionRevealItem: AppStateAction {
	var item: OCItem?

	public init(item: OCItem, children: [AppStateAction]? = nil) {
		super.init(with: children)
		self.item = item
	}

	override open class var supportsSecureCoding: Bool {
		return true
	}

	public required init?(coder: NSCoder) {
		item = coder.decodeObject(of: OCItem.self, forKey: "item")
		super.init(coder: coder)
	}

	override public func encode(with coder: NSCoder) {
		super.encode(with: coder)
		coder.encode(item, forKey: "item")
	}

	override public func perform(in clientContext: ClientContext, completion: @escaping AppStateAction.Completion) {
		if let item {
			_ = item.revealItem(from: nil, with: clientContext, animated: false, pushViewController: true, completion: { success in
				completion(nil, clientContext)
			})
		} else {
			completion(NSError.init(ocError: .unknown), clientContext)
		}
	}
}

public extension AppStateAction {
	static func reveal(item: OCItem, children: [AppStateAction]? = nil) -> AppStateActionRevealItem {
		return AppStateActionRevealItem(item: item, children: children)
	}
}
