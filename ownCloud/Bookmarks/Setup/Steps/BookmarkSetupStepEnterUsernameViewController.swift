//
//  BookmarkSetupStepEnterUsernameViewController.swift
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

class BookmarkSetupStepEnterUsernameViewController: BookmarkSetupStepViewController {
	var usernameField: UITextField?

	override func loadView() {
		stepTitle = OCLocalizedString("Username", nil)

		super.loadView()

		usernameField = buildTextField(withAction: UIAction(handler: { [weak self] _ in
			self?.updateState()
		}), autocorrectionType: .no, autocapitalizationType: .none, accessibilityLabel: OCLocalizedString("Username", nil), borderStyle: .roundedRect)
		usernameField?.textContentType = .username

		focusTextFields = [ usernameField! ]

		contentView = usernameField

		updateState()
	}

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		usernameField?.becomeFirstResponder()
	}

	func updateState() {
		if let username = usernameField?.text, username.count > 0 {
			continueButton.isEnabled = true
		} else {
			continueButton.isEnabled = false
		}
	}

	override func handleContinue() {
		if let username = usernameField?.text {
			setupViewController?.composer?.enterUsername(username, completion: composerCompletion)
		}
	}
}
