//
//  AccountConnectionPool.swift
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

public class AccountConnectionPool: NSObject {
	public typealias CompletionHandler = () -> Void

	public static var shared: AccountConnectionPool = AccountConnectionPool()

	var connectionsByBookmarkUUID: [String:AccountConnection] = [:]

	var taskQueue: OCAsyncSequentialQueue
	let serialQueue = DispatchQueue(label: "com.owncloud.connection-pool")

	public override init() {
		taskQueue = OCAsyncSequentialQueue(queue: serialQueue)

		super.init()
	}

	public func connection(for bookmark: OCBookmark) -> AccountConnection? {
		var connection: AccountConnection?
		let bookmarkUUID = bookmark.uuidString

		OCSynchronized(self) {
			OCSynchronized(connectionsByBookmarkUUID) {
				if let existingConnection = connectionsByBookmarkUUID[bookmarkUUID] {
					connection = existingConnection
				} else {
					connection = AccountConnection(bookmark: bookmark)
					connectionsByBookmarkUUID[bookmarkUUID] = connection
				}
			}

			if let connection {
				connection.add(consumer: AccountConnectionAuthErrorConsumer(for: connection))
			}
		}

		return connection
	}

	public func disconnectAll(_ completion: CompletionHandler?) {
		let waitGroup = DispatchGroup()

		OCSynchronized(self) {
			var connections: [AccountConnection] = []
			OCSynchronized(connectionsByBookmarkUUID) {
				connections = Array(connectionsByBookmarkUUID.values)
			}

			for connection in connections {
				waitGroup.enter()

				connection.disconnect { error in
					waitGroup.leave()
				}
			}
		}

		waitGroup.notify(queue: .main, execute: {
			completion?()
		})
	}

	public var activeConnections: [AccountConnection] {
		var connections: [AccountConnection] = []
		OCSynchronized(connectionsByBookmarkUUID) {
			connections = Array(connectionsByBookmarkUUID.values)
		}

		var activeConnections: [AccountConnection] = []

		for connection in connections {
			switch connection.status {
				case .offline, .noCore: break

				default:
					activeConnections.append(connection)
			}
		}

		return activeConnections
	}
}
