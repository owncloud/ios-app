//
//  ResourceViewHost.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 24.01.22.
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
import ownCloudApp

public class ResourceViewHost: OCViewHost, Themeable {
	private var hasRegistered : Bool = false

	deinit {
		if hasRegistered {
			Theme.shared.unregister(client: self)
		}
	}

	public override func didMoveToSuperview() {
		if self.superview != nil {
			if !hasRegistered {
				hasRegistered = true
				Theme.shared.register(client: self, applyImmediately: true)
			}
		}
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		if let themableViewProvider = activeViewProvider as? ThemableViewProvider {
			if themableViewProvider.needsRefreshOnThemeChange {
				reloadView()
			}
		}
	}
}

protocol ThemableViewProvider: OCViewProvider {
	var needsRefreshOnThemeChange : Bool { get }
}
