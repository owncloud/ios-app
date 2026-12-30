//
//  AccountAuthenticationUpdaterPasswordPromptViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 26.04.20.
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

class AccountAuthenticationUpdaterPasswordPromptViewController: StaticTableViewController {
	var headerText : String
	var validationHandler : PasswordValidationHandler?
	var validationQueue : OCAsyncSequentialQueue

	typealias PasswordValidationHandler = (_ password: String, _ completion: @escaping (_ error: Error?) -> Void) -> Void

	required init(passwordHeaderText: String, passwordValidationHandler : @escaping PasswordValidationHandler) {
		self.headerText = passwordHeaderText
		self.validationHandler = passwordValidationHandler

		self.validationQueue = OCAsyncSequentialQueue()

		super.init(style: .grouped)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	var passwordRow : StaticTableViewRow?

	override func viewDidLoad() {
		super.viewDidLoad()

		self.navigationItem.title = OCLocalizedString("Sign in", nil)
		self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: OCLocalizedString("Continue", nil), style: .done, target: self, action: #selector(startValidation(_:)))
		self.navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(dismissAnimated))

		self.navigationItem.rightBarButtonItem?.isEnabled = false

		passwordRow = StaticTableViewRow(secureTextFieldWithAction: { [weak self] (row, _, _) in
			self?.navigationItem.rightBarButtonItem?.isEnabled = ((row.value as? String)?.count ?? 0) > 0
		}, placeholder: OCLocalizedString("Password", nil), value: "", autocorrectionType: .no, autocapitalizationType: .none, enablesReturnKeyAutomatically: true, returnKeyType: .continue, identifier: "password", accessibilityLabel: OCLocalizedString("Password", nil))

		passwordRow?.textField?.delegate = self

		self.sections = [
			StaticTableViewSection(headerTitle: headerText, footerTitle: nil, identifier: nil, rows: [ passwordRow! ])
		]
	}

	var hud : ProgressHUDViewController?

	@objc func startValidation(_ sender: Any?) {
		if let password = self.passwordRow?.value as? String {
			self.validate(password: password)
		}
	}

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)

		passwordRow?.textField?.becomeFirstResponder()
	}

	func validate(password: String) {
		validationQueue.async { [weak self] (validationCompleted) in
			self?.hud = ProgressHUDViewController(on: self, label: OCLocalizedString("Verifying password…", nil))

			let hudCompletion: (((() -> Void)?) -> Void) = { [weak self] (completion) in
				OnMainThread {
					if self?.hud?.presenting == true {
						self?.hud?.dismiss(completion: completion)
					} else {
						completion?()
					}

					validationCompleted()
				}
			}

			self?.validationHandler?(password, { [weak self] (error) in
				hudCompletion({
					if error == nil {
						self?.dismissAnimated()
					} else {
						self?.view.shakeHorizontally()
					}
				})
			})
		}
	}

	override func dismissAnimated() {
		validationHandler = nil
		super.dismissAnimated()
	}
}

extension AccountAuthenticationUpdaterPasswordPromptViewController : UITextFieldDelegate {
	func textFieldShouldReturn(_ textField: UITextField) -> Bool {
		startValidation(textField)

		return false
	}
}
