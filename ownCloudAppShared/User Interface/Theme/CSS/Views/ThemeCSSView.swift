//
//  ThemeCSSView.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 20.03.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

open class ThemeCSSView: UIView, Themeable {
	private var hasRegistered : Bool = false

	public init() {
		super.init(frame: .zero)
	}

	public override init(frame: CGRect) {
		super.init(frame: frame)
	}

	convenience public init(withSelectors: [ThemeCSSSelector]) {
		self.init()
		cssSelectors = withSelectors
	}

	required public init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override open func didMoveToWindow() {
		super.didMoveToWindow()

		if window != nil, !hasRegistered {
			hasRegistered = true
			Theme.shared.register(client: self, applyImmediately: true)
		}
	}

	private var themeAppliers : [ThemeApplier] = []

	open func addThemeApplier(_ applier: @escaping ThemeApplier) {
		themeAppliers.append(applier)
	}

	open func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		for applier in themeAppliers {
			applier(theme, collection, event)
		}

		apply(css: collection.css, properties: [.fill])
	}
}
