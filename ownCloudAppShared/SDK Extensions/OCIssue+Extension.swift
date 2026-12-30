//
//  OCIssue+Extension.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 12.03.21.
//  Copyright © 2021 ownCloud GmbH. All rights reserved.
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

extension Error {
	public var isAuthenticationError : Bool {
		if let issueNSError = self as NSError? {
			return 	issueNSError.isOCError(withCode: .authorizationFailed) ||
			   	issueNSError.isOCError(withCode: .authorizationMethodNotAllowed) ||
			   	issueNSError.isOCError(withCode: .authorizationMethodUnknown) ||
			   	issueNSError.isOCError(withCode: .authorizationNoMethodData) ||
			   	issueNSError.isOCError(withCode: .authorizationNotMatchingRequiredUserID) ||
			   	issueNSError.isOCError(withCode: .authorizationMissingData)
		}

		return false
	}

	public var isNetworkConnectionError : Bool {
		if let error = self as NSError? {
			return error.isNetworkFailureError
		}

		return false
	}
}

extension OCIssue {
	public var authenticationError : NSError? {
		var nsError : NSError?

		if let issueNSError = self.error as NSError?, issueNSError.isAuthenticationError {
			nsError = issueNSError
		}

		return nsError
	}
}
