//
//  ThemedAlertController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 30.09.19.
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

import UIKit

public class ThemedAlertController: UIAlertController, Themeable {
	private var themeRegistered : Bool = false

	override open func viewDidLoad() {
		super.viewDidLoad()

		applyThemeCollection(theme: Theme.shared, collection: Theme.shared.activeCollection, event: .initial)
	}

	override open func viewWillAppear(_ animated: Bool) {
		Theme.shared.register(client: self, applyImmediately: true)
		super.viewWillAppear(animated)
	}

	open func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		let css = Theme.shared.activeCollection.css

		self.overrideUserInterfaceStyle = css.getUserInterfaceStyle(for: self)
		view.tintColor = css.getColor(.stroke, for: self)
	}

	deinit {
		Theme.shared.unregister(client: self)
	}
}
