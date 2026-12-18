//
//  CardIssueMessagePresenter.swift
//  ownCloud
//
//  Created by Felix Schwarz on 26.03.20.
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
import ownCloudAppShared

class CardIssueMessagePresenter: OCMessagePresenter {

	typealias CardIssueMessagePresenterViewControllerPresenter = (UIViewController) -> Void

	var bookmarkUUID : OCBookmarkUUID
	var presenter : CardIssueMessagePresenterViewControllerPresenter

	var isShowingCard : Bool = false
	var oneCardLimit : Bool

	init(with bookmarkUUID: OCBookmarkUUID, limitToSingleCard: Bool, presenter: @escaping CardIssueMessagePresenterViewControllerPresenter) {
		self.bookmarkUUID = bookmarkUUID
		self.oneCardLimit = limitToSingleCard
		self.presenter = presenter

		super.init()

		self.identifier = OCMessagePresenterIdentifier(rawValue: "card.\(bookmarkUUID.uuidString)")
	}

	override func presentationPriority(for message: OCMessage) -> OCMessagePresentationPriority {
		if message.localizedTitle != nil, let messageBookmarkUUID = message.bookmarkUUID, let bookmarkUUID = bookmarkUUID as UUID?, messageBookmarkUUID == bookmarkUUID, !oneCardLimit || (oneCardLimit && !isShowingCard) {
			return .high
		}

		return .wontPresent
	}

	override func present(_ message: OCMessage, completionHandler: @escaping (OCMessagePresentationResult, OCMessageChoice?) -> Void) {
		var options : [AlertOption] = []

		if let choices = message.choices {
			for choice in choices {
				let option = AlertOption(label: choice.label, type: choice.type, handler: { [weak self] (_, _) in
					self?.isShowingCard = false
					completionHandler(.didPresent, choice)
				})

				options.append(option)
			}
		}

		if options.count == 0 {
			options.append(AlertOption(label: OCLocalizedString("OK", nil), type: .default, handler: { [weak self] (_, _) in
				self?.isShowingCard = false
				completionHandler(.didPresent, nil)
			}))
		}

		if let localizedTitle = message.localizedTitle {
			var localizedHeader : String?

			if let messageBookmarkUUID = message.bookmarkUUID, (bookmarkUUID as UUID) != messageBookmarkUUID {
				if let messageBookmark = OCBookmarkManager.shared.bookmark(for: messageBookmarkUUID) {
					localizedHeader = messageBookmark.shortName
				}
			}

			let alertViewController = AlertViewController(localizedHeader: localizedHeader, localizedTitle: localizedTitle, localizedDescription: message.localizedDescription ?? "", options: options, dismissHandler: { [weak self] in
				self?.isShowingCard = false
				completionHandler(.didPresent, nil)
			})

			self.isShowingCard = true

			self.presenter(alertViewController)
		}
	}
}
