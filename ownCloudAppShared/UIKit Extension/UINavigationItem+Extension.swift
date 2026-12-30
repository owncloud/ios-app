//
//  UINavigationItem+Extension.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 08.12.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

public extension UINavigationItem {
	var titleLabel: ThemeCSSLabel? {
		let (items, _) = navigationContent.items(withIdentifier: "ios16-truncated-title-fix")
		return items.first?.titleView as? ThemeCSSLabel
	}

	var titleLabelText: String? {
		// In iOS 16, titles can get cut off when using UINavigationItem.title - this works around this bug
		get {
			return titleLabel?.text
		}

		set {
			if titleView == nil {
				let navigationTitleLabel = ThemeCSSLabel(withSelectors: [.title])
				navigationTitleLabel.font = UIFont.systemFont(ofSize: UIFont.buttonFontSize, weight: .semibold)
				navigationTitleLabel.lineBreakMode = .byTruncatingMiddle
				navigationTitleLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
				navigationTitleLabel.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)

				navigationContent.add(items: [
					NavigationContentItem(identifier: "ios16-truncated-title-fix", area: .title, priority: .lowest, position: .leading, titleView: navigationTitleLabel)
				])
			}

			titleLabel?.text = newValue
		}
	}
}
