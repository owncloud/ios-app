//
//  ThemeCSSTextField+Styled.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 13.12.24.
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

extension ThemeCSSTextField {
	static func formField(withPlaceholder: String?, text: String? = nil, accessibilityLabel: String? = nil) -> ThemeCSSTextField {
		let textField = ThemeCSSTextField()
		textField.translatesAutoresizingMaskIntoConstraints = false
		textField.setContentHuggingPriority(.required, for: .vertical)
		textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
		textField.placeholder = withPlaceholder
		textField.text = text
		textField.accessibilityLabel = accessibilityLabel
		textField.clearButtonMode = .whileEditing
		return textField
	}
}
