//
//  MediaFilesSettings.swift
//  ownCloud
//
//  Created by Michael Neuwert on 23.07.2019.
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
import ownCloudAppShared
import ownCloudSDK

extension UserDefaults {

	enum MediaFilesKeys : String {
		case DownloadMediaFiles = "media-download-files"
	}

	public var downloadMediaFiles: Bool {
		set {
			self.set(newValue, forKey: MediaFilesKeys.DownloadMediaFiles.rawValue)
		}

		get {
			return self.bool(forKey: MediaFilesKeys.DownloadMediaFiles.rawValue)
		}
	}
}

class MediaFilesSettingsSection: SettingsSection {
	private var enableStreamingSwitchRow: StaticTableViewRow?
	private var mediaUploadSettingsRow : StaticTableViewRow?

	override init(userDefaults: UserDefaults) {
		super.init(userDefaults: userDefaults)

		self.headerTitle = OCLocalizedString("Media Files", nil)
		self.identifier = "media-files"

		enableStreamingSwitchRow = StaticTableViewRow(switchWithAction: { [weak self] (_, sender) in
			if let enableSwitch = sender as? UISwitch {
				self?.userDefaults.downloadMediaFiles = enableSwitch.isOn
			}
			}, title: OCLocalizedString("Download instead of streaming", nil), value: self.userDefaults.downloadMediaFiles, identifier: "download-media")

		self.add(row: enableStreamingSwitchRow!)

		mediaUploadSettingsRow = StaticTableViewRow(valueRowWithAction: { [weak self] (_, _) in
			self?.pushMediaUploadSettings()
		}, title: OCLocalizedString("Media Upload", nil), value: "", accessoryType: .disclosureIndicator, identifier: "media-upload")

		self.add(row: mediaUploadSettingsRow!)
	}

	private func pushMediaUploadSettings() {
		let mediaUploadSettingsViewController = MediaUploadSettingsViewController(style: .insetGrouped)
		self.viewController?.navigationController?.pushViewController(mediaUploadSettingsViewController, animated: true)
	}
}
