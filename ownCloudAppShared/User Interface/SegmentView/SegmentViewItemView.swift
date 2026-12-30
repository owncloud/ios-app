//
//  SegmentViewItemView.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 29.09.22.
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

public class SegmentViewItemView: ThemeView, ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		switch item?.style {
			case .plain:   return [ .item, .plain ]
			case .label:   return [ .item, .label ]
			case .token:   return [ .item, .token ]
			case .chevron: return [ .item, .separator ]
			default: return [.item]
		}
	}

	weak var item: SegmentViewItem?

	var iconView: UIImageView?
	var titleView: UILabel?

	var titleViewHugging: UILayoutPriority = .required

	public init(with item: SegmentViewItem) {
		self.item = item

		super.init()

		isOpaque = false
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	open override func setupSubviews() {
		super.setupSubviews()
		compose()
	}

	open func compose() {
		guard let item else { return }

		let rootView = self
		var views : [UIView] = []

		rootView.setContentHuggingPriority(.required, for: .horizontal)
		rootView.setContentHuggingPriority(.required, for: .vertical)

		if let icon = item.icon {
			iconView = UIImageView()
			iconView?.cssSelector = .icon
			iconView?.image = icon.withRenderingMode(item.iconRenderingMode ?? .alwaysTemplate)
			iconView?.contentMode = .scaleAspectFit
			iconView?.translatesAutoresizingMaskIntoConstraints = false
			iconView?.setContentHuggingPriority(.required, for: .horizontal)
			iconView?.setContentHuggingPriority(.required, for: .vertical)
			iconView?.setContentCompressionResistancePriority(.required, for: .horizontal)
			iconView?.setContentCompressionResistancePriority(.required, for: .vertical)
			if let accessibilityLabel = item.accessibilityLabel {
				iconView?.isAccessibilityElement = true
				iconView?.accessibilityLabel = accessibilityLabel
			}
			views.append(iconView!)
		}

		if let title = item.title {
			titleView = ThemeCSSLabel(withSelectors: [.title])
			titleView?.translatesAutoresizingMaskIntoConstraints = false
			titleView?.text = title
			if let titleLinebreakMode = item.titleLinebreakMode {
				titleView?.lineBreakMode = titleLinebreakMode
			}
			if let titleTextStyle = item.titleTextStyle {
				if let titleTextWeight = item.titleTextWeight {
					titleView?.font = .preferredFont(forTextStyle: titleTextStyle, with: titleTextWeight)
				} else {
					titleView?.font = .preferredFont(forTextStyle: titleTextStyle)
				}
			}
			titleView?.setContentHuggingPriority(titleViewHugging, for: .horizontal)
			titleView?.setContentHuggingPriority(.required, for: .vertical)
			titleView?.setContentCompressionResistancePriority(.required, for: .vertical)
			titleView?.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)

			views.append(titleView!)
		}

		if let embedView = item.embedView {
			embedView.translatesAutoresizingMaskIntoConstraints = false
			views.append(embedView)
		}

		embedHorizontally(views: views, insets: item.insets, limitHeight: item.segmentView?.limitVerticalSpaceUsage ?? false, spacingProvider: { leadingView, trailingView in
			if trailingView == self.titleView, leadingView == self.iconView {
				return item.iconTitleSpacing
			}

			return nil
		})

		switch item.cornerStyle {
			case .none, .sharp:
				layer.cornerRadius = 0

			case .round(let points):
				layer.cornerRadius = points
		}

		alpha = item.alpha
	}

	public override func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		super.applyThemeCollection(theme: theme, collection: collection, event: event)

		if let iconView {
			iconView.tintColor = collection.css.getColor(.stroke, for: iconView)
		}

		backgroundColor = collection.css.getColor(.fill, for: self)
	}
}
