//
//  ThemeCertificateViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 23.08.18.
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
import ownCloudUI

public class ThemeCertificateViewController: OCCertificateViewController, Themeable {
	override public func viewDidLoad() {
		super.viewDidLoad()

		Theme.shared.register(client: self, applyImmediately: true)
	}

	deinit {
		Theme.shared.unregister(client: self)
	}

	var cellBackgroundColor: UIColor?

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		tableView.backgroundColor = collection.css.getColor(.fill, selectors: [.grouped], for:tableView)
		tableView.separatorColor = collection.css.getColor(.fill, selectors: [.separator], for:tableView)

		self.sectionHeaderTextColor = collection.css.getColor(.stroke, selectors: [.cell, .sectionHeader], for:tableView) ?? .secondaryLabel

		self.lineTitleColor = collection.css.getColor(.stroke, selectors: [.label, .secondary], for:tableView) ?? .secondaryLabel
		self.lineValueColor = collection.css.getColor(.stroke, selectors: [.label, .primary], for:tableView) ?? .label

		cellBackgroundColor = collection.css.getColor(.fill, selectors: [.grouped, .table, .cell], for:nil)
	}

	override public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell : UITableViewCell = super.tableView(tableView, cellForRowAt: indexPath)

		cell.backgroundColor = cellBackgroundColor

		return cell
	}
}
