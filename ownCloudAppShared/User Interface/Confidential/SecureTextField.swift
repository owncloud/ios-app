//
//  SecureTextField.swift
//  ownCloud
//
//  Created by Matthias Hühne on 09.12.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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

class SecureTextField : UITextField {
	override init(frame: CGRect) {
		super.init(frame: .zero)
		self.isSecureTextEntry = true
		self.translatesAutoresizingMaskIntoConstraints = false
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	var secureContainerView: UIView {
		guard !ConfidentialManager.shared.allowScreenshots else {
			let view = UIView()
			view.translatesAutoresizingMaskIntoConstraints = false

			return view
		}

		if let secureView = self.subviews.filter({ subview in
			type(of: subview).description().contains("CanvasView")
		}).first {
			secureView.translatesAutoresizingMaskIntoConstraints = false
			secureView.isUserInteractionEnabled = true
			return secureView
		}

		// If screenshot protection was not possible, force close the application.
		exit(0)
	}

	override var canBecomeFirstResponder: Bool { false }
	override func becomeFirstResponder() -> Bool { false }
}
