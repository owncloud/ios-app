//
//  ThemeCSSLabel.swift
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

open class ThemeCSSLabel: UILabel, Themeable {
	private var _hasRegistered = false

	convenience public init(withSelectors: [ThemeCSSSelector]?) {
		self.init()
		cssSelectors = withSelectors
	}

	open override func didMoveToWindow() {
		super.didMoveToWindow()

		if window != nil, !_hasRegistered {
			_hasRegistered = true
			Theme.shared.register(client: self, applyImmediately: true)
		}
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		apply(css: collection.css, properties: [.stroke])

		if event == .initial {
			// For some reason, setting .textColor at the time the view moved to the window doesn't seem
			// to be sufficient during launch, so for the initial color setting perform the action once more
			// in the next runloop cycle
			OnMainThread {
				self.apply(css: collection.css, properties: [.stroke])
			}
		}
	}
}
