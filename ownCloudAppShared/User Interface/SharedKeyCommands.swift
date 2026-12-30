//
//  SharedKeyCommands.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 29.03.23.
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

extension PasscodeViewController {
	// Moved over from KeyCommands.swift to be usable across app and extensions
	public override var keyCommands: [UIKeyCommand]? {
		var keyCommands : [UIKeyCommand] = []
		for i in 0 ..< 10 {
			keyCommands.append(
				UIKeyCommand.ported(input:String(i),
						    modifierFlags: [],
						    action: #selector(self.performKeyCommand(sender:)),
						    discoverabilityTitle: String(i))
			)
		}

		keyCommands.append(
			UIKeyCommand.ported(input: "\u{8}",
					    modifierFlags: [],
					    action: #selector(self.performKeyCommand(sender:)),
					    discoverabilityTitle: OCLocalizedString("Delete", nil))
		)

		if cancelButton?.isHidden == false {
			keyCommands.append(

				UIKeyCommand.ported(input: UIKeyCommand.inputEscape,
						    modifierFlags: [],
						    action: #selector(self.performKeyCommand(sender:)),
						    discoverabilityTitle: OCLocalizedString("Cancel", nil))
			)
		}

		return keyCommands
	}

	override open var canBecomeFirstResponder: Bool {
		return true
	}

	@objc func performKeyCommand(sender: UIKeyCommand) {
		guard let key = sender.input else {
			return
		}

		switch key {
			case "\u{8}":
				deleteLastDigit()
			case UIKeyCommand.inputEscape:
				cancelHandler?(self)
			default:
				appendDigit(digit: key)
		}

	}
}
