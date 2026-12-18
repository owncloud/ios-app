//
//  BookmarkSetupStepEnterURLViewController.swift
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
import ownCloudAppShared
import ownCloudSDK

class BookmarkSetupStepEnterURLViewController: BookmarkSetupStepViewController {
	var urlTextField: UITextField?

	override func loadView() {
		stepTitle = OCLocalizedString("Server URL", nil)

		super.loadView()

		urlTextField = buildTextField(withAction: UIAction(handler: { [weak self] _ in
			self?.updateState()
		}), placeholder: "https://", keyboardType: .URL, autocorrectionType: .no, autocapitalizationType: .none, accessibilityLabel: OCLocalizedString("Server URL", nil), borderStyle: .roundedRect)

		urlTextField?.text = setupViewController?.composer?.configuration.url?.absoluteString

		focusTextFields = [ urlTextField! ]

		contentView = urlTextField

		updateState()
	}

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		urlTextField?.becomeFirstResponder()
	}

	func updateState() {
		if let urlString = urlTextField?.text, urlString.count > 0, NSURL(username: nil, password: nil, afterNormalizingURLString: urlString, protocolWasPrepended: nil) != nil {
			continueButton.isEnabled = true
		} else {
			continueButton.isEnabled = false
		}
	}

	override func handleContinue() {
		if let urlString = urlTextField?.text {
			setupViewController?.composer?.enterURL(urlString, completion: composerCompletion)
		}
	}
}
