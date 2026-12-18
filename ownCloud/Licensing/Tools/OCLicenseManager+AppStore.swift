//
//  OCLicenseManager+AppStore.swift
//  ownCloud
//
//  Created by Felix Schwarz on 12.12.19.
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

extension OCLicenseManager {
	@objc func restorePurchases(on viewController: UIViewController, with completionHandler: OCLicenseAppStoreRestorePurchasesCompletionHandler? = nil) {
		if let appStoreProvider = OCLicenseManager.appStoreProvider {
			let hud : ProgressHUDViewController? = ProgressHUDViewController(on: nil)

			hud?.present(on: viewController, label: OCLocalizedString("Restoring purchases…", nil))

			appStoreProvider.restorePurchases(completionHandler: { (error) in
				let completion = {
					OnMainThread {
						if let error = error {
							let alert = ThemedAlertController(title: OCLocalizedString("Error restoring purchases", nil), message: error.localizedDescription, preferredStyle: .alert)

							alert.addAction(UIAlertAction(title: OCLocalizedString("OK", nil), style: .default, handler: nil))

							viewController.present(alert, animated: true, completion: nil)
						}

						completionHandler?(error)
					}
				}

				OnMainThread {
					if hud != nil {
						hud?.dismiss(completion: completion)
					} else {
						completion()
					}
				}
			})
		}
	}
}

#endif
