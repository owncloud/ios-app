//
//  LicenseOfferButton.swift
//  ownCloud
//
//  Created by Felix Schwarz on 11.12.19.
//  Copyright © 2019 ownCloud GmbH. All rights reserved.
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

#if !DISABLE_APPSTORE_LICENSING

import UIKit
import ownCloudAppShared

class LicenseOfferButton: ThemeButton {
	var originalTitle : String?

	init(purchaseButtonWithTitle title: String, target: Any? = nil, action: Selector? = nil) {
		super.init(frame: .zero)

		self.translatesAutoresizingMaskIntoConstraints = false
		self.setContentCompressionResistancePriority(.required, for: .horizontal)
		self.setContentCompressionResistancePriority(.required, for: .vertical)
		self.configuration = .filled()
		self.buttonFont = UIFont.systemFont(ofSize: UIFont.labelFontSize)
		self.buttonVerticalPadding = -5
		self.buttonHorizontalPadding = 23
		self.buttonCornerRadius = .round

		self.cssSelector = .purchase

		originalTitle = title
		self.setTitle(title, for: .normal)

		if let action = action {
			self.addTarget(target, action: action, for: .primaryActionTriggered)
		}
	}

	init(subscribeButtonWithTitle title: String, target: Any? = nil, action: Selector? = nil) {
		super.init(frame: .zero)

		self.translatesAutoresizingMaskIntoConstraints = false
		self.configuration = .filled()
		self.buttonFont = UIFont.systemFont(ofSize: UIFont.labelFontSize)

		self.buttonVerticalPadding = 15
		self.buttonCornerRadius = .medium

		self.cssSelector = .purchase

		self.setTitle(title, for: .normal)

		if let action = action {
			self.addTarget(target, action: action, for: .primaryActionTriggered)
		}
	}

	required init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
}

#endif
