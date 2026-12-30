//
//  RecentLocation+Interactions.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 21.05.25.
//  Copyright © 2025 ownCloud GmbH. All rights reserved.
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

extension RecentLocation : DataItemSelectionInteraction {
	func handleSelection(in viewController: UIViewController?, with context: ClientContext?, completion: ((Bool, Bool) -> Void)?) -> Bool {
		// Determine if this location is presented in the context of a ClientLocationPickerViewController ..
		var parentViewController = viewController

		while !(parentViewController is ClientLocationPickerViewController) && parentViewController?.parent != nil {
			parentViewController = parentViewController?.parent
		}

		// .. if it is: navigate to the location!
		if let locationPicker = (parentViewController as? ClientLocationPickerViewController)?.locationPicker, let location {
			locationPicker.navigate(to: location)
			return true
		}

		return false
	}
}
