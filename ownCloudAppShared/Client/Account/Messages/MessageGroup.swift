//
//  MessageGroup.swift
//  ownCloud
//
//  Created by Felix Schwarz on 25.05.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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

public class MessageGroup: NSObject {
	public var identifier : OCMessageCategoryIdentifier?

	private var _groupTitle : String?
	public var groupTitle : String? {
		get {
			// Derive group title
			if let identifier = identifier, let issueTemplate = OCMessageTemplate(forIdentifier: OCMessageTemplateIdentifier(rawValue: identifier.rawValue)) {
				_groupTitle = issueTemplate.categoryName
			}

			return _groupTitle
		}
		set {
			_groupTitle = newValue
		}
	}

	public var messages : [OCMessage] = []

	public init(with message: OCMessage) {
		identifier = message.categoryIdentifier
		messages = [message]
	}
}
