//
//  DriveGridCell.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 29.11.22.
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
import ownCloudSDK

extension UIAction.Identifier {
	static let ocMoreAction = UIAction.Identifier(rawValue: "ocMoreAction")
}

class DriveGridCell: DriveHeaderCell {
	private var disabledLabel: UIView?
	var isDisabled: Bool = false {
		didSet {
			if isDisabled == oldValue { return }

			// Remove disabled label (if any)
			disabledLabel?.removeFromSuperview()
			disabledLabel = nil

			if isDisabled {
				// Create and add disabled label
				disabledLabel = ComposedMessageView.infoBox(image: nil, title: OCLocalizedString("Disabled", nil), withRoundedBackgroundView: true)
				if let disabledLabel {
					embed(centered: disabledLabel)
				}
			}
		}
	}

	override var suggestedCellHeight: CGFloat? {
		return nil
	}

	override func configure() {
		super.configure()

		contentView.layer.cornerRadius = 8
		titleLabel.numberOfLines = 1
		titleLabel.lineBreakMode = .byTruncatingTail
		subtitleLabel.numberOfLines = 1
		subtitleLabel.lineBreakMode = .byTruncatingTail

		configureMoreButton()

		titleLabel.isAccessibilityElement = false
		subtitleLabel.isAccessibilityElement = false
		isAccessibilityElement = true
		accessibilityTraits = .button

		contentView.addSubview(moreButton)
	}

	override func updateConfiguration(using state: UICellConfigurationState) {
		super.updateConfiguration(using: state)
		self.cssSelectors = state.isFocused ? [.header, .drive, .focused] : [.header, .drive]
		applyThemeCollection(theme: Theme.shared, collection: Theme.shared.activeCollection, event: .update)
	}

	override func configureLayout() {
		super.configureLayout()

		moreButton.setContentHuggingPriority(.required, for: .horizontal)

		NSLayoutConstraint.activate([
			titleLabel.centerYAnchor.constraint(equalTo: moreButton.centerYAnchor),
			titleLabel.trailingAnchor.constraint(equalTo: moreButton.leadingAnchor, constant: -10),
			moreButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10)
		])
	}

	override var title: String? {
		didSet {
			accessibilityLabel = title?.redacted()
		}
	}

	override var subtitle: String? {
		didSet {
			subtitleLabel.text = subtitle?.redacted() ?? " " // Ensure the grid cells' titles align by always showing a subtitle - if necessary, an empty one
			accessibilityHint = subtitle?.redacted()
		}
	}

	override func applyThemeCollectionToCellContents(theme: Theme, collection: ThemeCollection, state: ThemeItemState) {
		super.applyThemeCollectionToCellContents(theme: theme, collection: collection, state: state)

		darkBackgroundView.applyThemeCollection(theme: theme, collection: collection, event: .update)
		moreButton.apply(css: collection.css, properties: [.stroke, .fill])
	}
}
