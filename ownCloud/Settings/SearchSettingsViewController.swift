//
//  SearchSettingsViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 29.11.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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
import ownCloudAppShared

class SearchSettingsViewController: StaticTableViewController {

	private var defaultScopeSection : StaticTableViewSection?

	private func addDefaultScopeSection() {
		var scopeRows: [StaticTableViewRow] = []
		let defaultScopeIdentifier = SearchScope.defaultSearchScopeIdentifier

		for descriptor in SearchScopeDescriptor.all {
			scopeRows.append(StaticTableViewRow(radioItemWithAction: { staticRow, sender in
				SearchScope.defaultSearchScopeIdentifier = descriptor.identifier
			}, groupIdentifier: "scope", value: descriptor.identifier, icon: descriptor.icon, title: descriptor.localizedName, subtitle: descriptor.localizedDescription, selected: descriptor.identifier == defaultScopeIdentifier))
		}

		defaultScopeSection = StaticTableViewSection(headerTitle: OCLocalizedString("Default search scope", nil), footerTitle: "", identifier: "default-search-scope", rows: scopeRows)
		addSection(defaultScopeSection!)
	}

	override func viewDidLoad() {
		super.viewDidLoad()

		navigationItem.title = OCLocalizedString("Search Settings", nil)
		addDefaultScopeSection()
	}
}
