//
//  OCItem+AppExtension.swift
//  ownCloud
//
//  Created by Felix Schwarz on 06.07.20.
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

public extension OCItem {
	private static var _iconsRegistered : Bool = false
	static func registerIcons() {
		if !_iconsRegistered {
			_iconsRegistered = true

			for iconName in self.validIconNames {
				Theme.shared.add(tvgResourceFor: iconName)
			}
		}
	}

	func icon(fitInSize: CGSize) -> UIImage? {
		if let iconName = self.iconName {
			return Theme.shared.image(for: iconName, size: fitInSize)
		}

		return nil
	}
}
