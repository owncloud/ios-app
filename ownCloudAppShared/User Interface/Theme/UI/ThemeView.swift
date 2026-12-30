//
//  ThemeView.swift
//  ownCloud
//
//  Created by Felix Schwarz on 27.11.18.
//  Copyright © 2018 ownCloud GmbH. All rights reserved.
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

open class ThemeView: ThemeCSSView {
	// Important implementation difference: ThemeCSSView makes the initial themeing calls only when moved to a window (=> becomes part of visible view hiearchy), ThemeView did this when moved to a subview (=> may still be in view setup)
	private var hasSetupSubviews = false

	override open func didMoveToSuperview() {
		super.didMoveToSuperview()

		if self.superview != nil {
			if !hasSetupSubviews {
				hasSetupSubviews = true
				setupSubviews()
			}
		}
	}

	override open func didMoveToWindow() {
		if window != nil, !hasSetupSubviews {
			hasSetupSubviews = true
			setupSubviews()
		}

		super.didMoveToWindow()
	}

	open func setupSubviews() {
		// Override point for subclasses
		// Themeing is performed at a later time, when moved into a visible view tree (window)
	}
}
