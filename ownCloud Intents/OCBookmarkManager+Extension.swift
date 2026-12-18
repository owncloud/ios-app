//
//  Account+Extension.swift
//  ownCloudAppShared
//
//  Created by Matthias Hühne on 29.08.19.
//  Copyright © 2019 ownCloud GmbH. All rights reserved.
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

@available(iOS 13.0, *)
extension OCBookmarkManager {

	var accountList : [Account] {
		var accountList : [Account] = []
		accountList = OCBookmarkManager.shared.bookmarks.map { (bookmark) -> Account in
			let account = Account(identifier: bookmark.uuidString, display: bookmark.shortName)
			account.name = bookmark.shortName
			account.serverURL = bookmark.url
			account.uuid = bookmark.uuidString

			return account
		}

		return accountList
	}

	func accountBookmark(for uuidString: String) -> (OCBookmark, Account)? {
		if let bookmark = bookmark(forUUIDString: uuidString) {
			let account = Account(identifier: bookmark.uuidString, display: bookmark.shortName)
			account.name = bookmark.shortName
			account.serverURL = bookmark.url
			account.uuid = bookmark.uuidString

			return (bookmark, account)
		}

		return nil
	}

}
