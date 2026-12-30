//
//  MediaUploadSettingsViewController.swift
//  ownCloud
//
//  Created by Michael Neuwert on 22.05.20.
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
import ownCloudApp
import ownCloudAppShared

class MediaUploadSettingsViewController: StaticTableViewController {

	private var proPhotoSettingsSection: StaticTableViewSection?
	private var autoUploadSection : AutoUploadSettingsSection?
	private var backgroundUploadsSection : BackgroundUploadsSettingsSection?
	private var licenseObserver : OCLicenseObserver?

	deinit {
		NotificationCenter.default.removeObserver(self, name: .OCBookmarkManagerListChanged, object: nil)
	}

	override func viewDidLoad() {
		super.viewDidLoad()
		navigationItem.title = OCLocalizedString("Media Upload", nil)

		if let userDefaults = OCAppIdentity.shared.userDefaults {
			proPhotoSettingsSection = ProPhotoUploadSettingsSection(userDefaults: userDefaults)
			self.addSection(MediaExportSettingsSection(userDefaults: userDefaults))
		}

		NotificationCenter.default.addObserver(self, selector: #selector(reconsiderSections), name: .OCBookmarkManagerListChanged, object: nil)

		licenseObserver = OCLicenseManager.shared.observeProducts(nil, features: [ .photoProFeatures ], in: OCLicenseEnvironment(), withOwner: self) { [weak self] (_, _, _) in
			self?.reconsiderSections()
		}
	}

	@objc private func reconsiderSections() {
		OnMainThread {
			guard let proSettingsSection = self.proPhotoSettingsSection, let userDefaults = OCAppIdentity.shared.userDefaults else { return }

			if OCBookmarkManager.shared.bookmarks.count > 0 {
				if self.autoUploadSection == nil {
					self.autoUploadSection = AutoUploadSettingsSection(userDefaults: userDefaults)

					self.autoUploadSection?.changeHandler = { [weak self] in
						self?.backgroundUploadsSection?.updateUI()
					}
				}
				if self.backgroundUploadsSection == nil {
					self.backgroundUploadsSection = BackgroundUploadsSettingsSection(userDefaults: userDefaults)
				}

				if let autoUploadSection = self.autoUploadSection, !autoUploadSection.attached {
					self.addSection(autoUploadSection)
				}
				if let backgroundUploadsSection = self.backgroundUploadsSection {
					if !backgroundUploadsSection.attached, backgroundUploadsSection.rows.count > 0, (userDefaults.instantUploadPhotos || userDefaults.instantUploadVideos) {
						if let autoUploadSection = self.autoUploadSection, let index = self.indexForSection(autoUploadSection) {
							self.insertSection(backgroundUploadsSection, at: (index + 1), animated: true)
						} else {
							self.addSection(backgroundUploadsSection)
						}
					} else if !userDefaults.instantUploadPhotos, !userDefaults.instantUploadVideos {
						self.removeSection(backgroundUploadsSection, animated: true)
					}
				}
			} else {
				if let autoUploadSection = self.autoUploadSection, autoUploadSection.attached {
					self.removeSection(autoUploadSection)
					self.autoUploadSection = nil
				}
				if let backgroundUploadsSection = self.backgroundUploadsSection, backgroundUploadsSection.attached, !userDefaults.instantUploadPhotos, !userDefaults.instantUploadVideos {
					self.removeSection(backgroundUploadsSection)
					self.backgroundUploadsSection = nil
				}
			}

			if OCLicenseEnterpriseProvider.numberOfEnterpriseAccounts > 0 || OCLicenseManager.shared.authorizationStatus(forFeature: .photoProFeatures, in: OCLicenseEnvironment()) == .granted {
				if !proSettingsSection.attached {
					self.addSection(proSettingsSection)
				}
			} else {
				if proSettingsSection.attached {
					self.removeSection(proSettingsSection)
				}
			}
		}
	}
}
