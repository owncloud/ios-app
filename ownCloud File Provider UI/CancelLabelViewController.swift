//
//  CancelLabelViewController.swift
//  ownCloud File Provider UI
//
//  Created by Matthias Hühne on 25.02.21.
//  Copyright © 2021 ownCloud GmbH. All rights reserved.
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
import FileProviderUI
import ownCloudApp
import ownCloudAppShared

class CancelLabelViewController: UIViewController {

	@IBOutlet var label : UILabel!
	@IBOutlet var button : ThemeButton!

	typealias CancelAction = (() -> Void)

	var cancelAction: CancelAction?

	func updateCancelLabels(with message: String, buttonLabel: String? = nil) {
		let collection = Theme.shared.activeCollection

		view.cssSelector = .toolbar
		button.cssSelector = .cancel

		view.apply(css: collection.css, properties: [.fill])
		label.apply(css: collection.css, properties: [.stroke])

		self.label.text = message
		self.button.setTitle(buttonLabel ?? OCLocalizedString("Cancel", nil), for: .normal)
	}

	@IBAction func cancelScreen() {
		self.dismiss(animated: true) {
			self.cancelAction?()
		}
	}

}
