//
//  AccountConnectionErrorHandler.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 28.11.22.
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

public protocol AccountAuthenticationHandlerBookmarkEditingHandler: AnyObject {
	func handleAuthError(for viewController: UIViewController, error: NSError, editBookmark: OCBookmark?, preferredAuthenticationMethods: [OCAuthenticationMethodIdentifier]?)
}

open class AccountConnectionErrorHandler: NSObject, AccountConnectionCoreErrorHandler {
	var connection: AccountConnection
	var consumer: AccountConnectionConsumer?
	var context: ClientContext

	init(for context: ClientContext, connection: AccountConnection? = nil) {
		self.context = context
		self.connection = connection ?? context.accountConnection!

		super.init()

		consumer = AccountConnectionConsumer(owner: self, coreErrorHandler: self)
		self.connection.add(consumer: consumer!)
	}

	deinit {
		connection.remove(consumer: consumer!)
	}

	public func account(connnection: AccountConnection, handleError error: Error?, issue inIssue: OCIssue?) -> Bool {
		var issue = inIssue
		var nsError = error as NSError?

		Log.debug("Received error \(nsError?.description ?? "nil")), issue \(issue?.description ?? "nil")")

		if let authError = issue?.authenticationError {
			// Turn issues that are just converted authorization errors back into errors and discard the issue
			nsError = authError
			issue = nil
		}

		Log.debug("Received error \(nsError?.description ?? "nil")), issue \(issue?.description ?? "nil")")

		if nsError?.isAccountConnectionAuthenticationError == true {
			return false
		} else {
			context.alertQueue?.async { [weak self] (queueCompletionHandler) in
				var presentIssue : OCIssue? = issue
				var queueCompletionHandlerScheduled : Bool = false

				if issue == nil, let error = error {
					presentIssue = OCIssue(forError: error, level: .error, issueHandler: nil)
				}

				if presentIssue != nil {
					var presentViewController : UIViewController?
					var onViewController : UIViewController?

					if let startViewController = self?.context.presentationViewController {
						var hostViewController : UIViewController = startViewController

						while hostViewController.presentedViewController != nil,
						      hostViewController.presentedViewController?.isBeingDismissed == false {
							hostViewController = hostViewController.presentedViewController!
						}

						onViewController = hostViewController
					}

					if let presentIssue = presentIssue, presentIssue.type == .multipleChoice {
						presentViewController = ThemedAlertController(with: presentIssue, completion: queueCompletionHandler)
					} else if let onViewController = onViewController, let presentIssue = presentIssue {
						IssuesCardViewController.present(on: onViewController, issue: presentIssue, bookmark: self?.connection.bookmark, completion: { [weak presentIssue] (response) in
							switch response {
								case .cancel:
									presentIssue?.reject()

								case .approve:
									presentIssue?.approve()

								case .dismiss: break
							}
							queueCompletionHandler()
						})

						queueCompletionHandlerScheduled = true
					}

					if let presentViewController = presentViewController, let onViewController = onViewController {
						queueCompletionHandlerScheduled = true
						onViewController.present(presentViewController, animated: true, completion: nil)
					}
				}

				if !queueCompletionHandlerScheduled {
					queueCompletionHandler()
				}
			}
		}

		return true
	}
}
