//
//  Action+UserInterface.swift
//  ownCloud
//
//  Created by Felix Schwarz on 17.07.20.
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

extension Action {
	// MARK: - Provide Card view controller

	class public func cardViewController(for item: OCItem, with context: ActionContext, progressHandler: ActionProgressHandler? = nil, completionHandler: ((Action, Error?) -> Void)? = nil) -> UIViewController? {
		guard let core = context.core else { return nil }

		let tableViewController = MoreStaticTableViewController(style: .insetGrouped)
		let header = MoreViewHeader(for: item, with: core)
		let moreViewController = FrameViewController(header: header, viewController: tableViewController)
		let actions = Action.sortedApplicableActions(for: context)

		actions.forEach({
			$0.actionWillRunHandler = { [weak moreViewController] (_ donePreparing: @escaping () -> Void) in
				moreViewController?.dismiss(animated: true, completion: donePreparing)
			}

			$0.progressHandler = progressHandler

			$0.completionHandler = completionHandler
		})

		let actionsRows: [StaticTableViewRow] = actions.compactMap({return $0.provideStaticRow()})

		tableViewController.addSection(StaticTableViewSection(headerTitle: nil, identifier: "actions-section", rows: actionsRows))

		return moreViewController
	}
}

// MARK: - Licensing
extension Action {
	public func proceedWithLicensing(from viewController: UIViewController) -> Bool {
		if !isLicensed {
			if let core = core, let requirements = type(of:self).licenseRequirements {
				OnMainThread {
					#if !DISABLE_APPSTORE_LICENSING
					OCLicenseManager.appStoreProvider?.refreshProductsIfNeeded(completionHandler: { (error) in
						OnMainThread {
							if error != nil {
								let alertController = ThemedAlertController(with: OCLocalizedString("Error loading product info from App Store", nil), message: error!.localizedDescription)

								viewController.present(alertController, animated: true)
							} else {
								let offersViewController = LicenseOffersViewController(withFeature: requirements.feature, in: core.licenseEnvironment)

								viewController.present(asCard: FrameViewController(header: offersViewController.cardHeaderView!, viewController: offersViewController), animated: true)
							}
						}
					})
					#endif
				}
			}

			return false
		}

		return true
	}
}

// MARK: - Sharing
private extension Action {
	private class func dismiss(presentingController: UIViewController, andPresent viewController: UIViewController, on hostViewController: UIViewController?) {
		presentingController.dismiss(animated: true)

		guard let hostViewController = hostViewController else { return }

		let navigationController = ThemeNavigationController(rootViewController: viewController)

		hostViewController.present(navigationController, animated: true, completion: nil)
	}
}
