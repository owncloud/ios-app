//
//  UIViewController+Extension.swift
//  ownCloud
//
//  Created by Michael Neuwert on 23.01.2019.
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

public extension UIViewController {

	var topMostViewController: UIViewController {

		if let presented = self.presentedViewController, presented.isBeingDismissed == false {
			 return presented.topMostViewController
		 }

		 if let navigation = self as? UINavigationController {
			 return navigation.visibleViewController?.topMostViewController ?? navigation
		 }

		 if let tab = self as? UITabBarController {
			 return tab.selectedViewController?.topMostViewController ?? tab
		 }

		 return self
	 }

	@objc @discardableResult func openURL(_ url: URL) -> Bool {
		var responder: UIResponder? = self.navigationController
		while responder != nil {
			if let application = responder as? UIApplication {
				application.open(url, options: [:], completionHandler: nil)
				return true
			}
			responder = responder?.next
		}
		return false
	}
}
