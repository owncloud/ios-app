//
//  MessageQueueExample.swift
//  ownCloud
//
//  Created by Felix Schwarz on 14.06.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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

/*
		// Example of using the MessageQueueExample:

		MessageQueueExample.shared.postMessage("One-off message"", 			withResponseHandling: false, preventDuplicates: true, bookmark: OCBookmarkManager.shared.bookmarks.first!)
		MessageQueueExample.shared.postMessage("One-off message (duplicate)"", 		withResponseHandling: false, preventDuplicates: true, bookmark: OCBookmarkManager.shared.bookmarks.first!)
		MessageQueueExample.shared.postMessage("One-off message (another duplicate)"", 	withResponseHandling: false, preventDuplicates: true, bookmark: OCBookmarkManager.shared.bookmarks.first!)

		MessageQueueExample.shared.postMessage("Make a choice", withResponseHandling: true, preventDuplicates: false, bookmark: OCBookmarkManager.shared.bookmarks.first!)
*/

extension OCMessageOriginIdentifier {
	static let queueExample: OCMessageOriginIdentifier  =  OCMessageOriginIdentifier(rawValue: "queue-example")
}

class MessageQueueExample: NSObject, OCMessageResponseHandler {
	static let shared : MessageQueueExample = {
		let example : MessageQueueExample = MessageQueueExample()

		example.registerForHandling()

		return example
	}()

	func postMessage(_ title: String, withResponseHandling: Bool, preventDuplicates: Bool, bookmark: OCBookmark) {
		let message = OCMessage(origin: withResponseHandling ? .queueExample : .dynamic, // .dynamic means we don't have to handle the response in order to get it removed; to re-identify your own messages, use your own origin identifier
					bookmarkUUID: bookmark.uuid,
					date: nil,
					uuid: preventDuplicates ? (withResponseHandling ? UUID(uuidString: "68753A44-4D6F-1226-9C60-0050E4C00067") : UUID(uuidString: "68753A44-4D6F-1226-9C60-0050E4C00068")) : nil, // If a message with the same UUID is still unresolved, the new message will be discarded, avoiding duplicates
					title: title,
					description: "Hello world",
					choices: withResponseHandling ? [
						OCMessageChoice(of: .default, identifier: .OK, label: OCLocalizedString("OK", nil), metaData: nil),
						OCMessageChoice(of: .regular, identifier: .retry, label: OCLocalizedString("Retry", nil), metaData: nil),
						OCMessageChoice(of: .destructive, identifier: .cancel, label: OCLocalizedString("Cancel", nil), metaData: nil)
					] : [
						OCMessageChoice(of: .regular, identifier: .OK, label: OCLocalizedString("OK", nil), metaData: nil)
					])

		// message.categoryIdentifier = // specify a category identifier if you want to allow user notifications and grouping of this message. Make sure you first register a OCMessageTemplate via OCMessageTemplate.registerTemplates() so that the choices are also available in notifications. Otherwise, behaviour is undefined
		message.representedObject = NSUUID()

		Log.debug("Enqueuing message with representedObject \(String(describing: message.representedObject))")

		OCMessageQueue.global.enqueue(message)
	}

	func registerForHandling() {
		OCMessageQueue.global.add(responseHandler: self)
	}

	func deregisterForHandling() {
		OCMessageQueue.global.remove(responseHandler: self)
	}

	func handleResponse(to message: OCMessage) -> Bool {
		// For the handler to be called, it must have been added to the queue first (=> see registerForHandling())

		if message.originIdentifier == .queueExample { // message originated from here
			Log.debug("Message with representedObject \(String(describing: message.representedObject)) was responded to with choice \(message.pickedChoice?.identifier.rawValue ?? "???")")

			return true
		}

		return false
	}
}
