//
//  DriveHeaderCell.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 20.04.22.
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

class DriveHeaderCell: DriveListCell {
	let darkBackgroundView = ThemeCSSView()

	var coverObservation : NSKeyValueObservation?
	var isRequestingCoverImage : Bool = true {
		didSet {
			recomputeHeight()
		}
	}

	weak var collectionViewController: CollectionViewController?
	var collectionItemRef: CollectionViewController.ItemRef?

	var coverImageHeightConstraint : NSLayoutConstraint?

	deinit {
		Theme.shared.unregister(client: self)
		coverObservation?.invalidate()
	}

	override init(frame: CGRect) {
		super.init(frame: frame)
		setupHighContrastMode()
		updateForContrastMode()
	}
	
	@MainActor required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	var contrastObservation: NSObjectProtocol?

	func setupHighContrastMode() {
		contrastObservation = NotificationCenter.default.addObserver(forName: UIAccessibility.darkerSystemColorsStatusDidChangeNotification, object: nil, queue: .main, using: { [weak self] _ in
			self?.updateForContrastMode()
		})
	}

	func updateForContrastMode() {
		if UIAccessibility.isDarkerSystemColorsEnabled {
			titleLabel.backgroundColor = UIColor(white: 0, alpha: 0.8)
			subtitleLabel.backgroundColor = UIColor(white: 0, alpha: 0.8)
		} else {
			titleLabel.backgroundColor = .clear
			subtitleLabel.backgroundColor = .clear
		}
	}

	override func configure() {
		cssSelectors = [.header, .drive]

		darkBackgroundView.translatesAutoresizingMaskIntoConstraints = false
		darkBackgroundView.cssSelector = .semicover

		contentView.clipsToBounds = true

		super.configure()

		titleLabel.font = UIFont.preferredFont(forTextStyle: .title1, with: .bold)
		titleLabel.makeLabelWrapText()

		subtitleLabel.font = UIFont.preferredFont(forTextStyle: .headline, with: .semibold)
		subtitleLabel.makeLabelWrapText()

		textOuterSpacing = 16

		coverImageResourceView.fallbackView = nil
		coverImageResourceView.cssSelector = .cover
		if let suggestedCellHeight {
			coverImageHeightConstraint = coverImageResourceView.heightAnchor.constraint(greaterThanOrEqualToConstant: suggestedCellHeight)
		}

		contentView.insertSubview(darkBackgroundView, belowSubview: titleLabel)

		coverObservation = coverImageResourceView.observe(\ResourceViewHost.contentStatus, options: [.initial], changeHandler: { [weak self] viewHost, _ in
			self?.darkBackgroundView.isHidden = (viewHost.contentStatus != .fromResource)
			self?.recomputeHeight()
		})
	}

	var suggestedCellHeight: CGFloat? {
		var newHeight : CGFloat = 160

		if !isRequestingCoverImage && (coverImageResourceView.contentStatus == .none) {
			newHeight = 80
		}

		return newHeight
	}

	func recomputeHeight() {
		if let newHeight = suggestedCellHeight, let constantHeight = coverImageHeightConstraint?.constant, constantHeight != newHeight {
			coverImageHeightConstraint?.constant = newHeight

			if let collectionViewController = collectionViewController, let collectionItemRef = collectionItemRef {
				collectionViewController.performDataSourceUpdate(with: { updateDone in
					collectionViewController.collectionViewDataSource.requestReconfigurationOfItems([collectionItemRef], animated: false)
					updateDone()
				})
			}
		}
	}

	override func applyThemeCollectionToCellContents(theme: Theme, collection: ThemeCollection, state: ThemeItemState) {
		coverImageResourceView.backgroundColor = collection.css.getColor(.fill, for: coverImageResourceView)

		// Different look (unified with navigation bar, problematic in light mode):
		// coverImageResourceView.backgroundColor = collection.navigationBarColors.backgroundColor

		titleLabel.textColor = .white
		subtitleLabel.textColor = .white
	}

	override func configureLayout() {
		var constraints = [
			coverImageResourceView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
			coverImageResourceView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
			coverImageResourceView.topAnchor.constraint(equalTo: contentView.topAnchor),
			coverImageResourceView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

			titleLabel.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: textOuterSpacing),

			titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: textOuterSpacing),
			titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -textOuterSpacing).with(priority: .defaultHigh), // make constraint "overridable" for DriveGridCell subclass
			titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -textInterSpacing),

			subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: textOuterSpacing),
			subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -textOuterSpacing).with(priority: .defaultHigh), // make constraint "overridable" for DriveGridCell subclass
			subtitleLabel.bottomAnchor.constraint(equalTo: coverImageResourceView.bottomAnchor, constant: -textOuterSpacing),

			darkBackgroundView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
			darkBackgroundView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
			darkBackgroundView.topAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -textOuterSpacing),
			darkBackgroundView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
		]

		if let coverImageHeightConstraint {
			constraints.append(coverImageHeightConstraint)
		}

		NSLayoutConstraint.activate(constraints)
	}
}

extension ThemeCSSSelector {
	static let drive = ThemeCSSSelector(rawValue: "drive")
	static let cover = ThemeCSSSelector(rawValue: "cover")
	static let semicover = ThemeCSSSelector(rawValue: "semicover")
}
