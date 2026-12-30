//
//  LicenseInAppProductListViewController.swift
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

#if !DISABLE_APPSTORE_LICENSING

import UIKit
import ownCloudApp
import ownCloudAppShared

class LicenseInAppProductListViewController: StaticTableViewController {
	init() {
		super.init(style: .grouped)

		self.navigationItem.title = OCLocalizedString("Pro Features", nil)

		self.toolbarItems = [
			UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
			UIBarButtonItem(title: OCLocalizedString("Restore purchases", nil), style: .plain, target: self, action: #selector(restorePurchases)),
			UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
		]

		NotificationCenter.default.addObserver(self, selector: #selector(bookmarkManagerListUpdated(_:)), name: .OCBookmarkManagerListChanged, object: nil)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	deinit {
		NotificationCenter.default.removeObserver(self, name: .OCBookmarkManagerListChanged, object: nil)
	}

	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)

		self.navigationController?.toolbar.isTranslucent = false
		self.navigationController?.isToolbarHidden = false

		provideContent()
	}

	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)

		self.navigationController?.isToolbarHidden = true
	}

	@objc func bookmarkManagerListUpdated(_ notification: Notification?) {
		OnMainThread { [weak self] in
			self?.generateContent()
		}
	}

	func provideContent() {
		OCLicenseManager.appStoreProvider?.refreshProductsIfNeeded(completionHandler: { [weak self] (error) in
			OnMainThread {
				if error != nil {
					let alertController = ThemedAlertController(with: OCLocalizedString("Error loading product info from App Store", nil), message: error!.localizedDescription, action: { [weak self] in
						self?.navigationController?.popViewController(animated: true)
					})

					self?.present(alertController, animated: true)
				} else {
					self?.generateContent()
				}
			}
		})
	}

	private weak var proFeaturesSection : StaticTableViewSection?
	private weak var noBookmarksSection : StaticTableViewSection?

	func generateContent() {
		if OCBookmarkManager.shared.bookmarks.count == 0 {
			if noBookmarksSection == nil {
				let section = StaticTableViewSection(headerTitle: "", identifier: "no-bookmarks")

				section.add(row: StaticTableViewRow(message: OCLocalizedString("In order to accurately determine your current licensing status, please add one or more accounts first.", nil), title: OCLocalizedString("No accounts found", nil), style: .warning))

				noBookmarksSection = section
				self.addSection(section)
			}
		} else {
			if let noBookmarksSection = noBookmarksSection {
				self.removeSection(noBookmarksSection)
			}
		}

		if proFeaturesSection == nil {
			let section = StaticTableViewSection(headerTitle: OCLocalizedString("Pro Features", nil), identifier: "pro-features")
			let environment = OCLicenseEnvironment()

			if let iapMessages = OCLicenseManager.shared.inAppPurchaseMessage(forFeature: nil) {
				let messageRow = StaticTableViewRow(message: iapMessages, icon: UIImage(named: "info-icon")?.scaledImageFitting(in: CGSize(width: 24, height: 24)), style: .warning, identifier: "iap-messages")

				section.add(row: messageRow)
			}

			if let features = OCLicenseManager.shared.features(withOffers: true) {
				for feature in features {
					section.add(row: StaticTableViewRow(customView: LicenseInAppPurchaseFeatureView(with: feature, in: environment, baseViewController: self), inset: UIEdgeInsets(top: 15, left: 18, bottom: 15, right: 18)))
				}
			}

			if section.rows.count > 0 {
				proFeaturesSection = section
				self.addSection(section)
			}
		}
	}

	@objc func restorePurchases() {
		OCLicenseManager.shared.restorePurchases(on: self) { (error) in
			if error == nil {
				self.removeSections(self.sections)
				self.generateContent()
			}
		}
	}

}

#endif
