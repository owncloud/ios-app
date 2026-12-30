//
//  UIView+OCDataItem.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 31.05.22.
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
import ownCloudSDK

extension UIView : ownCloudSDK.OCDataItem, ownCloudSDK.OCDataItemVersioning {
	private static let associatedKeyViewUUID = malloc(1)!

	public var dataItemType: OCDataItemType {
		return .view
	}

	public var dataItemReference: OCDataItemReference {
		if let uuid = objc_getAssociatedObject(self, UIView.associatedKeyViewUUID) as? NSString {
			return uuid
		} else {
			let uuid = UUID().uuidString as NSString
			objc_setAssociatedObject(self, UIView.associatedKeyViewUUID, uuid, .OBJC_ASSOCIATION_RETAIN)
			return uuid
		}
	}

	public var dataItemVersion: OCDataItemVersion {
		return NSString(format: "%p", self)
	}
}
