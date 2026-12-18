//
//  PHPhotoLibrary+Extension.swift
//  ownCloud
//
//  Created by Michael Neuwert on 17.07.2019.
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
import Photos
import ownCloudAppShared

extension PHPhotoLibrary {

	class func requestAccess(completion:@escaping (_ accessGranted:Bool) -> Void) {
		let permisson = PHPhotoLibrary.authorizationStatus()

		func requestAuthorization() {
			PHPhotoLibrary.requestAuthorization({ newStatus in
				let authorized = newStatus == .authorized ? true : false
				OnMainThread {
					completion(authorized)
				}
			})
		}

		switch permisson {
		case .authorized:
			OnMainThread {
				completion(true)
			}

		case .notDetermined:
			requestAuthorization()

		default:
			requestAuthorization()
		}
	}
}
