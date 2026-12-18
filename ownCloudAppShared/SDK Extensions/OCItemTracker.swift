//
//  OCItemTracker.swift
//  ownCloudAppShared
//
//  Created by Matthias Hühne on 26.09.19.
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

public class OCItemTracker: NSObject, OCCoreDelegate {
	var itemTracking : OCCoreItemTracking?
	var startedTracking : Bool = false
	var completionHandler : CompletionHandler?
	var bookmark : OCBookmark?
	weak var requestedCore : OCCore?

	var connectionStatusObservation : NSKeyValueObservation?

	public typealias CompletionHandler = (_ error: Error?, _ core: OCCore?, _ item: OCItem?) -> Void

	@discardableResult
	public init(for bookmark: OCBookmark, at location: OCLocation, withErrorHandler: Bool = true, waitOnlineTimeout : TimeInterval? = nil, completionHandler: @escaping CompletionHandler) {
		super.init()

		self.bookmark = bookmark
		self.completionHandler = completionHandler

		OCCoreManager.shared.requestCore(for: bookmark, setup: { (core, error) in
			if withErrorHandler {
				core?.delegate = self
			}
		}, completionHandler: { (core, error) in
			if error == nil, let core = core {
				self.requestedCore = core

				if let timeout = waitOnlineTimeout {
					if core.connectionStatus == .online {
						// Core online -> begin tracking immediately
						self.beginTracking(at: location)
					} else {
						// Force-start tracking after timeout …
						OnMainThread(after: timeout) {
							self.beginTracking(at: location)
						}

						// … or start tracking when the connection status flips to online
						self.connectionStatusObservation = core.observe(\OCCore.connectionStatus, changeHandler: { (core, _) in
							if core.connectionStatus == .online {
								self.beginTracking(at: location)
							}
						})
					}
				} else {
					self.beginTracking(at: location)
				}
			} else {
				self.completeWith(error: error)
			}
		})
	}

	func beginTracking(at inLocation: OCLocation) {
		var startTracking = false

		let location = inLocation

		if let core = requestedCore, core.useDrives, location.driveID == nil, let personalDrive = core.personalDrive {
			location.driveID = personalDrive.rootLocation.driveID
		}

		OCSynchronized(self) {
			if !startedTracking {
				startedTracking = true
				startTracking = true
			}
		}

		if startTracking, let core = self.requestedCore {
			self.itemTracking = core.trackItem(at: location, trackingHandler: { [weak core] (error, item, isInitial) in
				if isInitial {
					self.itemTracking = nil
					self.completeWith(error: error, core: core, item: item)
				}
			})
		}
	}

	public func core(_ core: OCCore, handleError inError: Error?, issue: OCIssue?) {
		var error : Error? = inError

		if error == nil, let authError = issue?.authenticationError {
			error = authError
		}

		if let error = error {
			self.completeWith(error: error, core: core)
		}
	}

	func completeWith(error: Error? = nil, core: OCCore? = nil, item: OCItem? = nil) {
		var completion : CompletionHandler?
		var returnCore : Bool = false

		OCSynchronized(self) {
			if completionHandler != nil {
				completion = completionHandler
				completionHandler = nil
			}

			if requestedCore != nil {
				returnCore = true
				requestedCore = nil
			}
		}

		completion?(error, core, item)

		if returnCore, let bookmark = bookmark {
			connectionStatusObservation?.invalidate()
			connectionStatusObservation = nil

			OCCoreManager.shared.returnCore(for: bookmark, completionHandler: nil)
		}
	}
}
