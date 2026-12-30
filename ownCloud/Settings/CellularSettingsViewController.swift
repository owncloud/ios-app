//
//  CellularSettingsViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 20.05.20.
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
import ownCloudSDK
import ownCloudAppShared

class CellularSettingsViewController: StaticTableViewController {
	var changeHandler : (() -> Void)?

	private func updateCellularDataFooter() {
		var footerTitle = OCLocalizedString("Some cellular data may still be used. To completely avoid the usage of cellular data, please turn off access to cellular for the entire app in the Settings app.", nil)

		if let mainSwitchAllowed = OCCellularManager.shared.switch(withIdentifier: .main)?.allowed, mainSwitchAllowed {
			footerTitle = ""
		}

		if let section = self.sectionForIdentifier("main-section") {
			if footerTitle != section.footerTitle {
				section.footerTitle = footerTitle
				tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
			}
		}
	}

	private func buildRow(for identifier: OCCellularSwitchIdentifier) -> StaticTableViewRow? {
		var row : StaticTableViewRow?

		if let cellularSwitch = OCCellularManager.shared.switch(withIdentifier: identifier), let title = cellularSwitch.localizedName {
			row = StaticTableViewRow(switchWithAction: { [weak self] (row, _) in
				if let allow = row.value as? Bool {
					OCCellularManager.shared.switch(withIdentifier: identifier)?.allowed = allow
				}

				if identifier == .main {
					self?.updateCellularDataFooter()
					self?.updateSwitchesVisibility()
				}

				self?.changeHandler?()
			}, title: title, value: cellularSwitch.allowed, identifier: cellularSwitch.identifier.rawValue)
		}

		return row
	}

	override func viewDidLoad() {
		super.viewDidLoad()

		navigationItem.title = OCLocalizedString("Cellular Data Usage", nil)

		if OCConnection.allowCellular {
			let mainSection = StaticTableViewSection(headerTitle: OCLocalizedString("General", nil), footerTitle: "", identifier: "main-section", rows: [
				buildRow(for: .main)!
			])

			addSection(mainSection)

			updateCellularDataFooter()

			switchesSection = StaticTableViewSection(headerTitle: OCLocalizedString("By feature", nil), identifier: "options-section")

			for cellularSwitch in OCCellularManager.shared.switches {
				if cellularSwitch.identifier != .main, cellularSwitch.localizedName != nil, let switchRow = buildRow(for: cellularSwitch.identifier) {
					switchesSection?.add(row: switchRow)
				}
			}

			updateSwitchesVisibility(animated: false)
		} else {
			let cellularDisabledSection = StaticTableViewSection(headerTitle: OCLocalizedString("General", nil), identifier: "cellular-disabled-section", rows: [
				StaticTableViewRow(label: OCLocalizedString("Cellular Data Usage have been disabled via MDM configuration. Please contact your administrator for more information.", nil))
			])

			addSection(cellularDisabledSection)
		}
	}

	private var switchesSection : StaticTableViewSection?

	private func updateSwitchesVisibility(animated: Bool = true) {
		if OCCellularManager.shared.switch(withIdentifier: .main)?.allowed == true {
			if switchesSection?.attached == false, let switchesSection = switchesSection {
				addSection(switchesSection, animated: animated)
			}
		} else {
			if switchesSection?.attached == true, let switchesSection = switchesSection {
				removeSection(switchesSection, animated: animated)
			}
		}
	}
}
