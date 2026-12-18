//
//  RecentLocationCell.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 21.05.25.
//  Copyright © 2025 ownCloud GmbH. All rights reserved.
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

class RecentLocationCell: UniversalItemListCell {
	override func prepareViews() {
		super.prepareViews()
		cssSelectors = [.recentLocation]
	}

	override func updateLayoutConstraints() {
		super.updateLayoutConstraints()

		// Limit title label to one line
		titleLabel.numberOfLines = 1

		// Add constraint to limit width
		let maxWidthConstraint = self.widthAnchor.constraint(lessThanOrEqualToConstant: 240)
		maxWidthConstraint.isActive = true // .. activate it ..

		// Clip contents to avoid very long account names spilling out of the cell
		clipsToBounds = true

		// .. and add it to self.cellConstraints
		var constraints = cellConstraints ?? []
		constraints.append(maxWidthConstraint)
		cellConstraints = constraints
	}

	override func updateConfiguration(using state: UICellConfigurationState) {
		super.updateConfiguration(using: state)

		let collection = Theme.shared.activeCollection
		var backgroundConfig = backgroundConfiguration?.updated(for: state)

		if state.isHighlighted || state.isSelected || (state.cellDropState == .targeted) {
			backgroundConfig?.backgroundColor = collection.css.getColor(.fill, state: [.highlighted], for: self)
		} else {
			backgroundConfig?.backgroundColor = collection.css.getColor(.fill, for: self)
		}

		backgroundConfig?.cornerRadius = 8

		backgroundConfiguration = backgroundConfig
	}
}

extension ThemeCSSSelector {
	static let recentLocation = ThemeCSSSelector(rawValue: "recentLocation")
}
