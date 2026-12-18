//
//  OCAction+UIAction.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 23.10.23.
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

public extension OCAction {
	func uiAction(with options: [OCActionRunOptionKey : Any]? = nil, redacted: Bool = false) -> UIAction {
		return UIAction(title: redacted ? title.redacted() : title, image: icon, attributes: [], handler: { action in
			self.run(options: options)
		})
	}

	func accessibilityCustomAction(with options: [OCActionRunOptionKey : Any]? = nil) -> UIAccessibilityCustomAction {
		return UIAccessibilityCustomAction(name: title, image: icon) { _ in
			self.run(options: options)
			return true
		}
	}
}
