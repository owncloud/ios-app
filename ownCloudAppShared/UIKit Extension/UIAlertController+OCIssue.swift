//
//  UIAlertController+OCIssue.swift
//  ownCloud
//
//  Created by Felix Schwarz on 18.06.18.
//  Copyright © 2018 ownCloud GmbH. All rights reserved.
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

public extension OCIssueChoice {
	var alertActionStyle : UIAlertAction.Style {
		switch type {
			case .cancel:
				return .cancel

			case .regular, .default:
				return .default

			case .destructive:
				return .destructive
		}
	}
}

public extension UIAlertController {
	convenience init(with issue: OCIssue, completion: (() -> Void)? = nil) {
		self.init(title: issue.localizedTitle, message: issue.localizedDescription, preferredStyle: .alert)

		if let choices = issue.choices {
			for choice in choices {
				self.addAction(UIAlertAction.init(title: choice.label, style: choice.alertActionStyle, handler: { (_) in
					issue.selectChoice(choice)
					completion?()
				}))
			}
		}
	}

	convenience init(with title: String, message: String, cancelLabel: String = OCLocalizedString("Cancel", nil), destructiveLabel: String, preferredStyle: UIAlertController.Style, destructiveAction action: @escaping () -> Void) {

		self.init(title: title, message: message, preferredStyle: preferredStyle)

		let cancelAction = UIAlertAction(title: cancelLabel, style: .cancel, handler: nil)
		let destructiveAction = UIAlertAction(title: destructiveLabel, style: .destructive) { (_) in
			action()
		}

		self.addAction(destructiveAction)
		self.addAction(cancelAction)
	}

	convenience init(with title: String, message: String, okLabel: String = OCLocalizedString("OK", nil), preferredStyle: UIAlertController.Style? = nil, action: (() -> Void)? = nil) {
		self.init(title: title, message: message, preferredStyle: (preferredStyle != nil) ? preferredStyle! : (UIDevice.current.isIpad ? .alert : .actionSheet))

		let okAction: UIAlertAction = UIAlertAction(title: okLabel, style: .default, handler: { (_) in
			action?()
		})

		self.addAction(okAction)
	}
}
