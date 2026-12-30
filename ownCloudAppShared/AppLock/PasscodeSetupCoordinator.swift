//
//  PasscodeSetupCoordinator.swift
//  ownCloud
//
//  Created by Michael Neuwert on 07.08.20.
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
import ownCloudApp
import LocalAuthentication

public enum PasscodeAction {
	case setup
	case delete
	case upgrade

	var localizedDescription : String {
		switch self {
		case .setup: return OCLocalizedString("Enter code", nil)
		case .delete: return OCLocalizedString("Delete code", nil)
		case .upgrade: return String(format: OCLocalizedString("Enter a new code with %ld digits", nil), AppLockSettings.shared.requiredPasscodeDigits)
		}
	}
}

public class PasscodeSetupCoordinator {

	public typealias PasscodeSetupCompletion = (_ cancelled:Bool) -> Void

	private var parentViewController: UIViewController
	private var action: PasscodeAction

	private var passcodeViewController: PasscodeViewController?
	private var passcodeFromFirstStep: String?
	private var completionHandler: PasscodeSetupCompletion?
	private var minPasscodeDigits: Int {
		if AppLockSettings.shared.requiredPasscodeDigits > 4 {
			return AppLockSettings.shared.requiredPasscodeDigits
		}
		return 4
	}
	private var maxPasscodeDigits: Int {
		if AppLockSettings.shared.maximumPasscodeDigits < minPasscodeDigits {
			return minPasscodeDigits
		}
		return AppLockSettings.shared.maximumPasscodeDigits
	}

	public class var isPasscodeSecurityEnabled: Bool {
		get {
			if ProcessInfo.processInfo.arguments.contains("UI-Testing") {
				return true
			} else {
				return AppLockSettings.shared.lockEnabled
			}
		}
		set(newValue) {
			AppLockSettings.shared.lockEnabled = newValue
		}
	}
	public class var isBiometricalSecurityEnabled: Bool {
		get {
			if ProcessInfo.processInfo.arguments.contains("UI-Testing") {
				return true
			} else {
				return AppLockSettings.shared.biometricalSecurityEnabled
			}
		}
		set(newValue) {
			AppLockSettings.shared.biometricalSecurityEnabled = newValue
		}
	}

	public init(parentViewController:UIViewController, action:PasscodeAction = .setup, completion:PasscodeSetupCompletion? = nil) {
		self.parentViewController = parentViewController
		self.action = action
		self.completionHandler = completion
	}

	public func start() {
		if self.action == .setup, self.minPasscodeDigits < self.maxPasscodeDigits {
			showDigitsCountSelectionUI()
		} else {
			var requiredDigits = AppLockManager.shared.passcode?.count ?? AppLockSettings.shared.requiredPasscodeDigits
			if self.action == .upgrade {
				requiredDigits = AppLockSettings.shared.requiredPasscodeDigits
			}
			showPasscodeUI(requiredDigits: requiredDigits)
		}
	}

	public func showPasscodeUI(requiredDigits: Int) {
		passcodeViewController = PasscodeViewController(cancelHandler: { (passcodeViewController) in
			passcodeViewController.dismiss(animated: true) {
				self.completionHandler?(true)
			}
		}, completionHandler: { (_, passcode) in
			if self.action == .delete {
				if passcode == AppLockManager.shared.passcode {
					// Success -> Remove stored passcode and unlock the app
					self.resetPasscode()
					self.passcodeViewController?.dismiss(animated: true, completion: {
						self.completionHandler?(false)
					})
				} else {
					// Entered passcode doesn't match saved ones
					self.updateUI(with: self.action.localizedDescription, errorMessage: OCLocalizedString("Incorrect code", nil))
				}
			} else { // Setup or Upgrade
				if self.passcodeFromFirstStep == nil {
					// 1) Enter passcode
					self.passcodeFromFirstStep = passcode
					self.updateUI(with: OCLocalizedString("Repeat code", nil))
				} else {
					// 2) Confirm passcode
					if self.passcodeFromFirstStep == passcode {
						// Confirmed passcode matches the original ones -> save and lock the app
						self.lock(with: passcode)
						self.showSuggestBiometricalUnlockUI()
					} else {
						//Passcode is not the same
						self.updateUI(with: self.action.localizedDescription, errorMessage: OCLocalizedString("The entered codes are different", nil))
					}
					self.passcodeFromFirstStep = nil
				}
			}
		}, hasCancelButton: !(AppLockSettings.shared.isPasscodeEnforced || self.action == .upgrade), requiredLength: requiredDigits)

		passcodeViewController?.message = self.action.localizedDescription
		if AppLockSettings.shared.isPasscodeEnforced {
			passcodeViewController?.errorMessage = OCLocalizedString("You are required to set the passcode", nil)
		}

		if parentViewController.presentedViewController != nil {
			parentViewController.dismiss(animated: false) { [weak self] in
				guard let passcodeController = self?.passcodeViewController else { return }
				self?.parentViewController.present(passcodeController, animated: false, completion: nil)
			}
		} else {
			parentViewController.present(passcodeViewController!, animated: true, completion: nil)
		}
	}

	public func showSuggestBiometricalUnlockUI() {
		if let biometricalSecurityName = LAContext().supportedBiometricsAuthenticationName() {
			if AppLockSettings.shared.biometricalSecurityEnabled {
				self.passcodeViewController?.dismiss(animated: true, completion: {
					self.completionHandler?(false)
				})
				if AppLockManager.supportedOnDevice {
					AppLockManager.shared.showLockscreenIfNeeded(setupMode: true)
				}
			} else {
				let alertController = ThemedAlertController(title: biometricalSecurityName, message: String(format:OCLocalizedString("Unlock using %@?", nil), biometricalSecurityName), preferredStyle: .alert)

				alertController.addAction(UIAlertAction(title: OCLocalizedString("Enable", nil), style: .default, handler: { _ in
					PasscodeSetupCoordinator.isBiometricalSecurityEnabled = true
					self.passcodeViewController?.dismiss(animated: true, completion: {
						self.completionHandler?(false)
					})
					if AppLockManager.supportedOnDevice {
						AppLockManager.shared.showLockscreenIfNeeded(setupMode: true)
					}
				}))

				alertController.addAction(UIAlertAction(title: OCLocalizedString("Disable", nil), style: .cancel, handler: { _ in
					PasscodeSetupCoordinator.isBiometricalSecurityEnabled = false
					self.passcodeViewController?.dismiss(animated: true, completion: {
						self.completionHandler?(false)
					})
				}))

				self.passcodeViewController?.present(alertController, animated: true, completion: {
				})
			}
		} else {
			self.passcodeViewController?.dismiss(animated: true, completion: {
				   self.completionHandler?(false)
			   })
		}
	}

	public func showDigitsCountSelectionUI() {
		var title = OCLocalizedString("Passcode option", nil)
		var message = OCLocalizedString("Please choose how many digits you want to use for the passcode lock?", nil)

		if AppLockSettings.shared.isPasscodeEnforced {
			title = OCLocalizedString("Passcode setup", nil)
			message = OCLocalizedString("To use the app, you need to create a passcode.", nil) + "\n\n" + message
		}

		let alertController = ThemedAlertController(title: title, message: message, preferredStyle: .alert)

		if let popoverController = alertController.popoverPresentationController {
			popoverController.sourceView = self.parentViewController.view
			popoverController.sourceRect = CGRect(x: self.parentViewController.view.bounds.midX, y: self.parentViewController.view.bounds.midY, width: 0, height: 0)
			popoverController.permittedArrowDirections = []
		}

		if !AppLockSettings.shared.isPasscodeEnforced {
			alertController.addAction(UIAlertAction(title: OCLocalizedString("Cancel", nil), style: .cancel, handler: { _ in
				self.completionHandler?(true)
			}))
		}

		var digit = self.maxPasscodeDigits
		while digit >= self.minPasscodeDigits {
			let currentDigit = digit
				alertController.addAction(UIAlertAction(title: String(format: OCLocalizedString("%ld digit code", nil), currentDigit), style: .default, handler: { _ in
					self.showPasscodeUI(requiredDigits: currentDigit)
				}))
			digit -= 2
		}

		parentViewController.present(alertController, animated: true, completion: nil)
	}

	public func startBiometricalFlow(_ enable:Bool) {

		passcodeViewController = PasscodeViewController(cancelHandler: { (passcodeViewController: PasscodeViewController) in
				passcodeViewController.dismiss(animated: true) {
				self.completionHandler?(true)
			}
		}, completionHandler: { (passcodeViewController: PasscodeViewController, passcode: String) in
			if passcode == AppLockManager.shared.passcode {
				// Success
				passcodeViewController.dismiss(animated: true, completion: {
					self.completionHandler?(false)
					PasscodeSetupCoordinator.isBiometricalSecurityEnabled = enable
				})
			} else {
				// Error
				passcodeViewController.errorMessage = OCLocalizedString("Incorrect code", nil)
				passcodeViewController.passcode = nil
			}
		}, requiredLength: AppLockManager.shared.passcode?.count ?? AppLockSettings.shared.requiredPasscodeDigits)

		passcodeViewController?.message = self.action.localizedDescription
		parentViewController.present(passcodeViewController!, animated: true, completion: nil)
	}

	private func resetPasscode() {
		AppLockManager.shared.passcode = nil
		AppLockManager.shared.unlocked = false
		PasscodeSetupCoordinator.isPasscodeSecurityEnabled = false
		PasscodeSetupCoordinator.isBiometricalSecurityEnabled = false
	}

	private func lock(with passcode:String) {
		AppLockManager.shared.passcode = passcode
		AppLockManager.shared.unlocked = true
		PasscodeSetupCoordinator.isPasscodeSecurityEnabled = true
	}

	private func updateUI(with message:String, errorMessage:String? = nil) {
		self.passcodeViewController?.message = message
		if errorMessage != nil {
			self.passcodeViewController?.errorMessage = errorMessage
		}
		self.passcodeViewController?.passcode = nil
	}
}
