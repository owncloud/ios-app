//
//  BookmarkComposerConfiguration.swift
//  ownCloud
//
//  Created by Felix Schwarz on 05.09.23.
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
import ownCloudApp
import ownCloudAppShared

class BookmarkComposerConfiguration {
	var bookmark: OCBookmark?

	var hasIntro: Bool = false
	var hasSettings: Bool = false

	var url: URL?
	var urlEditable: Bool = true

	var name: String?
	var nameEditable: Bool = true

	var helpButtonLabel: String?
	var helpButtonURL: URL?
	var helpMessage: String?

	init(bookmark: OCBookmark? = nil, hasIntro: Bool = false, hasSettings: Bool = true, url: URL? = nil, urlEditable: Bool = true, name: String? = nil, nameEditable: Bool, helpButtonLabel: String? = nil, helpButtonURL: URL? = nil, helpMessage: String? = nil) {
		self.bookmark = bookmark
		self.hasIntro = hasIntro
		self.hasSettings = hasSettings
		self.url = url
		self.urlEditable = urlEditable
		self.name = name
		self.nameEditable = nameEditable
		self.helpButtonLabel = helpButtonLabel
		self.helpButtonURL = helpButtonURL
		self.helpMessage = helpMessage
	}
}

extension BookmarkComposerConfiguration {
	static var newBookmarkConfiguration: BookmarkComposerConfiguration {
		return BookmarkComposerConfiguration(url: Branding.shared.profileURL, urlEditable: Branding.shared.profileAllowUrlConfiguration ?? true, name: Branding.shared.profileBookmarkName, nameEditable: Branding.shared.canEditAccount, helpButtonLabel: Branding.shared.profileHelpButtonLabel, helpButtonURL: Branding.shared.profileHelpURL, helpMessage: Branding.shared.profileOpenHelpMessage)
	}
}
