//
//  BookmarkSetupStepFinishedViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 06.09.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

class BookmarkSetupStepFinishedViewController: BookmarkSetupStepViewController {
	var bookmarkNameField: UITextField?

	override func loadView() {
		stepTitle = OCLocalizedString("Account setup complete", nil)

		if setupViewController?.configuration.nameEditable == true {
			stepMessage = OCLocalizedString("If you'd like to give the account a custom name, please enter it below:", nil)
		}

		continueButtonLabelText = OCLocalizedString("Done", nil)

		super.loadView()

		if setupViewController?.configuration.nameEditable == true {
			bookmarkNameField = buildTextField(withAction: UIAction(handler: { [weak self] _ in
				self?.updateName()
			}), placeholder: setupViewController?.composer?.bookmark.shortName ?? "Name", value: setupViewController?.composer?.bookmark.name ?? "", autocorrectionType: .no, autocapitalizationType: .none, accessibilityLabel: OCLocalizedString("Name", nil), borderStyle: .roundedRect)

			contentView = bookmarkNameField
		}
	}

	func updateName() {
		var name = bookmarkNameField?.text

		if name != nil, name?.count == 0 {
			name = nil
		}

		setupViewController?.composer?.setName(name)
	}

	override func handleContinue() {
		let bookmark = setupViewController?.composer?.addBookmark()
		setupViewController?.done(bookmark: bookmark)
	}
}
