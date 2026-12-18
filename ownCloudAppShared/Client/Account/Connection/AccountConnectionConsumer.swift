//
//  AccountConnectionConsumer.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 16.11.22.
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
import ownCloudApp

public protocol AccountConnectionCoreErrorHandler: AnyObject {
	func account(connnection: AccountConnection, handleError: Error?, issue: OCIssue?) -> Bool //!< Return true if you handled the error/issue - otherwise false to allow propagation to the next consumer
}

public protocol AccountConnectionStatusObserver: AnyObject {
	func account(connection: AccountConnection, changedStatusTo: AccountConnection.Status, initial: Bool)
	// func account(connection: AccountConnection, changedConnectionStatusTo: OCCoreConnectionStatus?)
}

public protocol AccountConnectionProgressUpdates: AnyObject {
	func account(connection: AccountConnection, progressSummary: ProgressSummary, autoCollapse: Bool)
}

@objc public protocol AccountConnectionMessageUpdates: AnyObject {
	@objc optional func handleMessageCountChanged(to count: Int)
	@objc optional func handleMessagesUpdates(messages: [OCMessage]?, groups : [MessageGroup]?)
}

public class AccountConnectionConsumer: NSObject {
	open weak var owner: AnyObject?

	// Fixed components - have to remain identical across the lifetime of an AccountConnectionConsumer object
	open var messagePresenter : OCMessagePresenter? // f.ex. a CardIssueMessagePresenter
	open var progressSummarizerNotificationHandler: ProgressSummarizerNotificationBlock?

	// Dynamic components - called as needed, allowed to change over time
	open var busyHandler: OCCoreBusyStatusHandler?

	open weak var coreErrorHandler: AccountConnectionCoreErrorHandler?
	open weak var statusObserver: AccountConnectionStatusObserver?

	open weak var progressUpdateHandler: AccountConnectionProgressUpdates?
	open weak var messageUpdateHandler: AccountConnectionMessageUpdates?

	public init(owner: AnyObject? = nil, messagePresenter: OCMessagePresenter? = nil, progressSummarizerNotificationHandler: ProgressSummarizerNotificationBlock? = nil, busyHandler: OCCoreBusyStatusHandler? = nil, coreErrorHandler: AccountConnectionCoreErrorHandler? = nil, statusObserver: AccountConnectionStatusObserver? = nil, progressUpdateHandler: AccountConnectionProgressUpdates? = nil, messageUpdateHandler: AccountConnectionMessageUpdates? = nil) {
		self.owner = owner
		self.messagePresenter = messagePresenter
		self.progressSummarizerNotificationHandler = progressSummarizerNotificationHandler
		self.busyHandler = busyHandler
		self.coreErrorHandler = coreErrorHandler
		self.statusObserver = statusObserver
		self.progressUpdateHandler = progressUpdateHandler
		self.messageUpdateHandler = messageUpdateHandler
	}
}
