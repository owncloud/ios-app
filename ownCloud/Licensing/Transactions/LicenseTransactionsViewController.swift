//
//  LicenseTransactionsViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 05.12.19.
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

#if !DISABLE_APPSTORE_LICENSING

import UIKit
import ownCloudApp
import ownCloudAppShared
import StoreKit

class LicenseTransactionsViewController: StaticTableViewController {
	init() {
		super.init(style: .grouped)

		self.navigationItem.title = OCLocalizedString("Purchases & Subscriptions", nil)

		self.toolbarItems = [
			UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
			UIBarButtonItem(title: OCLocalizedString("Restore purchases", nil), style: .plain, target: self, action: #selector(restorePurchases)),
			UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
		]

		fetchTransactions()
	}

	func fetchTransactions() {
		OCLicenseManager.shared.retrieveAllTransactions(completionHandler: { (error, transactionsByProvider) in
			if let error = error {
				let alert = ThemedAlertController(title: OCLocalizedString("Error fetching transactions", nil), message: error.localizedDescription, preferredStyle: .alert)

				alert.addAction(UIAlertAction(title: OCLocalizedString("OK", nil), style: .default, handler: nil))

				self.present(alert, animated: true, completion: nil)
			}

			if let transactionsByProvider = transactionsByProvider {
				self.generateContent(from: transactionsByProvider)
			}
		})
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)

		self.navigationController?.toolbar.isTranslucent = false
		self.navigationController?.isToolbarHidden = false
	}

	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)

		self.navigationController?.isToolbarHidden = true
	}

	func generateContent(from transactionsByProvider : [[OCLicenseTransaction]]) {
		for transactions in transactionsByProvider {
			var firstTransaction = true

			let sortedTransactions = transactions.sorted { (t1, t2) in
				return (t1.date?.timeIntervalSinceReferenceDate ?? Double.greatestFiniteMagnitude) > (t2.date?.timeIntervalSinceReferenceDate ?? Double.greatestFiniteMagnitude)
			}

			for transaction in sortedTransactions {
				if let tableRows = transaction.displayTableRows, tableRows.count > 0 {
					let section = StaticTableViewSection(headerTitle: firstTransaction ? transaction.provider?.localizedName : nil)

					for tableRow in tableRows {
						for (label, value) in tableRow {
							section.add(row: StaticTableViewRow(valueRowWithAction: nil, title: label, value: value))
						}
					}

					if let links = transaction.links {
						for (title, url) in links {
							section.add(row: StaticTableViewRow(rowWithAction: { [weak self] (_, _) in
								#if !targetEnvironment(macCatalyst)
								if url == OCLicenseAppStoreProvider.appStoreManagementURL, let windowScene = self?.view.window?.windowScene, !ProcessInfo.processInfo.isiOSAppOnMac {
									Task {
										do {
											try await AppStore.showManageSubscriptions(in: windowScene)
										} catch {
											Log.error("Error \(error) showing subscription manager")

											// Fallback to URL
											UIApplication.shared.open(url, options: [:], completionHandler: nil)
										}
									}
									return
								}
								#endif

								UIApplication.shared.open(url, options: [:], completionHandler: nil)
							}, title: title, alignment: .center))
						}
					}

					firstTransaction = false

					self.addSection(section)
				}
			}
		}
	}

	@objc func restorePurchases() {
		OCLicenseManager.shared.restorePurchases(on: self) { (error) in
			if error == nil {
				self.removeSections(self.sections)
				self.fetchTransactions()
			}
		}
	}
}

#endif
