//
//  BackgroundFetchUpdateTaskAction.swift
//  ownCloud
//
//  Created by Michael Neuwert on 13.06.2019.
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

class BackgroundFetchUpdateTaskAction : ScheduledTaskAction {

	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.background_update") }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.appBackgroundFetch] }
	override class var features : [String : Any]? { return [ FeatureKeys.runOnWifi : true] }

	override func run(background:Bool) {

		self.completion = { (task) in
			Log.log("Background fetch of updates finished with result \(String(describing: task.result))")
		}

		super.run(background: background)

		var errorCount = 0
		var lastError: Error = NSError(ocError: .internal)
		let coreUpdateGroup = DispatchGroup()

		// Iterate through bookmarks
		for bookmark in OCBookmarkManager.shared.bookmarks {

			// Request cores for the bookmarks and add them to the list
			coreUpdateGroup.enter()
			OCCoreManager.shared.requestCore(for: bookmark, setup:nil, completionHandler: { (core, error) in
				if core != nil {
					// Fetch updates from the backend
					core?.fetchUpdates(completionHandler: { (error, foundChanges) in

						if foundChanges {
							Log.log("Found changes in core \(String(describing: core))")
						}

						if error != nil {
							lastError = error!
							errorCount += 1
							Log.error("fetchUpdates() for \(String(describing: core)) returned with error \(error!)")
						} else {
							Log.log("Fetched updates for core \(String(describing: core))")
						}

						// Give up the core ASAP to minimize traffic
						OCCoreManager.shared.returnCore(for: bookmark, completionHandler: {
							coreUpdateGroup.leave()
						})
					})
				} else {
					Log.error("No core returned for bookmark \(bookmark), error: \(String(describing: error))")
					errorCount += 1
					// No core returned
					coreUpdateGroup.leave()
				}
			})
		}

		coreUpdateGroup.wait()
		if errorCount == 0 {
			self.result = .success(nil)
		} else {
			self.result = .failure(lastError)
		}
		self.completed()
	}
}
