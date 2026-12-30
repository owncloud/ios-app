//
//  DeletePathItemIntentHandler.swift
//  ownCloudAppShared
//
//  Created by Matthias Hühne on 30.08.19.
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
import Intents
import ownCloudSDK
import ownCloudAppShared

@available(iOS 13.0, *)
typealias DeletePathItemCompletionHandler = (DeletePathItemIntentResponse) -> Void

@available(iOS 13.0, *)
public class DeletePathItemIntentHandler: NSObject, DeletePathItemIntentHandling, OCCoreDelegate {
	weak var core : OCCore?
	var completionHandler: DeletePathItemCompletionHandler?

	func complete(with response: DeletePathItemIntentResponse) {
		if let completionHandler = completionHandler {
			self.completionHandler = nil

			if let bookmark = core?.bookmark {
				core = nil

				OCCoreManager.shared.returnCore(for: bookmark, completionHandler: {
					completionHandler(response)
				})
			} else {
				completionHandler(response)
			}
		}
	}

	public func core(_ core: OCCore, handleError error: Error?, issue: OCIssue?) {
		if issue?.authenticationError != nil {
			self.complete(with: DeletePathItemIntentResponse(code: .authenticationFailed, userActivity: nil))
		} else if let error = error, error.isAuthenticationError {
			self.complete(with: DeletePathItemIntentResponse(code: .authenticationFailed, userActivity: nil))
		} else if let error = error, error.isNetworkConnectionError {
			self.complete(with: DeletePathItemIntentResponse(code: .networkUnavailable, userActivity: nil))
		}
	}

	func handle(intent: DeletePathItemIntent, completion: @escaping DeletePathItemCompletionHandler) {

		guard IntentSettings.shared.isEnabled else {
			completion(DeletePathItemIntentResponse(code: .disabled, userActivity: nil))
			return
		}

		guard !AppLockManager.isPassCodeEnabled else {
			completion(DeletePathItemIntentResponse(code: .authenticationRequired, userActivity: nil))
			return
		}

		guard let path = intent.path, let uuid = intent.account?.uuid else {
			completion(DeletePathItemIntentResponse(code: .failure, userActivity: nil))
			return
		}

		guard let bookmark = OCBookmarkManager.shared.bookmark(forUUIDString: uuid) else {
			completion(DeletePathItemIntentResponse(code: .accountFailure, userActivity: nil))
			return
		}

		guard IntentSettings.shared.isLicensedFor(bookmark: bookmark) else {
			completion(DeletePathItemIntentResponse(code: .unlicensed, userActivity: nil))
			return
		}

		self.completionHandler = completion

		OCItemTracker(for: bookmark, at: .legacyRootPath(path)) { (error, core, item) in
			if error == nil, let targetItem = item, core != nil {
				OCCoreManager.shared.requestCore(for: bookmark, setup: { (core, error) in
					core?.delegate = self
				}, completionHandler: { (core, error) in
					if let core = core, error == nil {
						self.core = core

						let progress = core.delete(targetItem, requireMatch: true, resultHandler: { (error, _, _, _) in
							if error != nil {
								self.complete(with: DeletePathItemIntentResponse(code: (error as NSError?)?.isOCError(withCode: .itemNotFound) == true ? .pathFailure : .failure, userActivity: nil))
							} else {
								self.complete(with: DeletePathItemIntentResponse(code: .success, userActivity: nil))
							}
						})

						if progress == nil {
							self.complete(with: DeletePathItemIntentResponse(code: .failure, userActivity: nil))
						}
					} else {
						self.complete(with: DeletePathItemIntentResponse(code: (error?.isAuthenticationError == true) ? .authenticationFailed : ((error?.isNetworkConnectionError == true) ? .networkUnavailable : .failure), userActivity: nil))
					}
				})
			} else if core != nil {
				self.complete(with: DeletePathItemIntentResponse(code: (error?.isAuthenticationError == true) ? .authenticationFailed : ((error?.isNetworkConnectionError == true) ? .networkUnavailable : .pathFailure), userActivity: nil))
			} else {
				self.complete(with: DeletePathItemIntentResponse(code: .failure, userActivity: nil))
			}
		}
	}

	func resolveAccount(for intent: DeletePathItemIntent, with completion: @escaping (AccountResolutionResult) -> Void) {
		if let account = intent.account {
			completion(AccountResolutionResult.success(with: account))
		} else {
			completion(AccountResolutionResult.needsValue())
		}
	}

	func provideAccountOptions(for intent: DeletePathItemIntent, with completion: @escaping ([Account]?, Error?) -> Void) {
		completion(OCBookmarkManager.shared.accountList, nil)
	}

	@available(iOSApplicationExtension 14.0, *)
	func provideAccountOptionsCollection(for intent: DeletePathItemIntent, with completion: @escaping (INObjectCollection<Account>?, Error?) -> Void) {
		completion(INObjectCollection(items: OCBookmarkManager.shared.accountList), nil)
	}

	func resolvePath(for intent: DeletePathItemIntent, with completion: @escaping (INStringResolutionResult) -> Void) {
		if let path = intent.path {
			completion(INStringResolutionResult.success(with: path))
		} else {
			completion(INStringResolutionResult.needsValue())
		}
	}
}
