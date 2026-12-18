//
//  PendingMediaUploadTaskExtension.swift
//  ownCloud
//
//  Created by Michael Neuwert on 09.10.2019.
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

import Foundation
import ownCloudSDK
import ownCloudAppShared
import Photos

class PendingMediaUploadTaskExtension : ScheduledTaskAction {

	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.pending_media_upload") }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.appDidComeToForeground] }

	override func run(background:Bool) {

		Log.debug(tagged: ["REMAINING_MEDIA_UPLOAD"], "Preparing...")

		// Do we have a selected bookmark?
		guard let bookmark = OCBookmarkManager.lastBookmarkSelectedForConnection else {
			Log.debug(tagged: ["REMAINING_MEDIA_UPLOAD"], "No bookmark selected...")
			self.completed()
			return
		}

		MediaUploadQueue.shared.setNeedsScheduling(in: bookmark)

		self.completed()
	}
}
