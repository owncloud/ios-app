//
//  PurchasesSettingsSection.swift
//  ownCloud
//
//  Created by Felix Schwarz on 14.01.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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
import ownCloudAppShared

#if !DISABLE_APPSTORE_LICENSING
class PurchasesSettingsSection: SettingsSection {
	// MARK: - More Settings Cells

	private var purchasesRow: StaticTableViewRow?
	private var transactionsRow: StaticTableViewRow?

	override init(userDefaults: UserDefaults) {
		super.init(userDefaults: userDefaults)

		self.headerTitle = OCLocalizedString("In-App Purchases", nil)
		self.identifier = "settings-purchases-section"

		createRows()
		updateUI()
	}

	// MARK: - Creation of the rows
	private func createRows() {
		purchasesRow = StaticTableViewRow(rowWithAction: { (row, _) in
			row.viewController?.navigationController?.pushViewController(LicenseInAppProductListViewController(), animated: true)
		}, title: OCLocalizedString("Pro Features", nil), accessoryType: .disclosureIndicator, identifier: "pro-features")

		transactionsRow = StaticTableViewRow(rowWithAction: { (row, _) in
			row.viewController?.navigationController?.pushViewController(LicenseTransactionsViewController(), animated: true)
		}, title: OCLocalizedString("Purchases & Subscriptions", nil), accessoryType: .disclosureIndicator, identifier: "purchases")
	}

	// MARK: - Update UI
	func updateUI() {
		var rows : [StaticTableViewRow] = []

		if let purchasesRow = purchasesRow {
			rows.append(purchasesRow)
		}

		if let transactionsRow = transactionsRow {
			rows.append(transactionsRow)
		}

		add(rows: rows)
	}
}
#endif
