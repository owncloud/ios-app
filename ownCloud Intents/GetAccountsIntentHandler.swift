//
//  GetAccountsIntentHandler.swift
//  ownCloud
//
//  Created by Matthias Hühne on 24.07.19.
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
public class GetAccountsIntentHandler: NSObject, GetAccountsIntentHandling {

	func handle(intent: GetAccountsIntent, completion: @escaping (GetAccountsIntentResponse) -> Void) {

		guard IntentSettings.shared.isEnabled else {
			completion(GetAccountsIntentResponse(code: .disabled, userActivity: nil))
			return
		}

		// if enabled, but not a valid license
		//completion(GetAccountIntentResponse(code: .unlicensed, userActivity: nil))

		guard !AppLockManager.isPassCodeEnabled else {
			completion(GetAccountsIntentResponse(code: .authenticationRequired, userActivity: nil))
			return
		}

		completion(GetAccountsIntentResponse.success(accountList: OCBookmarkManager.shared.accountList))
	}

	func confirm(intent: GetAccountsIntent, completion: @escaping (GetAccountsIntentResponse) -> Void) {
        completion(GetAccountsIntentResponse(code: .ready, userActivity: nil))
	}
}

@available(iOS 13.0, *)
extension GetAccountsIntentResponse {

    public static func success(accountList: [Account]) -> GetAccountsIntentResponse {
        let intentResponse = GetAccountsIntentResponse(code: .success, userActivity: nil)
        intentResponse.accountList = accountList
        return intentResponse
    }

}
