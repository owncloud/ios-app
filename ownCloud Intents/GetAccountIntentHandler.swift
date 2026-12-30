//
//  GetAccountsIntentHandler.swift
//  ownCloud
//
//  Created by Matthias Hühne on 29.09.19.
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
public class GetAccountIntentHandler: NSObject, GetAccountIntentHandling {

	func handle(intent: GetAccountIntent, completion: @escaping (GetAccountIntentResponse) -> Void) {

		guard IntentSettings.shared.isEnabled else {
			completion(GetAccountIntentResponse(code: .disabled, userActivity: nil))
			return
		}

		guard !AppLockManager.isPassCodeEnabled else {
			completion(GetAccountIntentResponse(code: .authenticationRequired, userActivity: nil))
			return
		}

		guard let uuid = intent.accountUUID else {
			completion(GetAccountIntentResponse(code: .failure, userActivity: nil))
			return
		}

		guard let (bookmark, account) = OCBookmarkManager.shared.accountBookmark(for: uuid) else {
			completion(GetAccountIntentResponse(code: .accountFailure, userActivity: nil))
			return
		}

		guard IntentSettings.shared.isLicensedFor(bookmark: bookmark) else {
			completion(GetAccountIntentResponse(code: .unlicensed, userActivity: nil))
			return
		}

		completion(GetAccountIntentResponse.success(account: account))
	}

	func resolveAccountUUID(for intent: GetAccountIntent, with completion: @escaping (INStringResolutionResult) -> Void) {
		if let account = intent.accountUUID {
			completion(INStringResolutionResult.success(with: account))
		} else {
			completion(INStringResolutionResult.needsValue())
		}
	}

	func confirm(intent: GetAccountIntent, completion: @escaping (GetAccountIntentResponse) -> Void) {
        completion(GetAccountIntentResponse(code: .ready, userActivity: nil))
	}
}

@available(iOS 13.0, *)
extension GetAccountIntentResponse {

    public static func success(account: Account) -> GetAccountIntentResponse {
        let intentResponse = GetAccountIntentResponse(code: .success, userActivity: nil)
        intentResponse.account = account
        return intentResponse
    }

}
