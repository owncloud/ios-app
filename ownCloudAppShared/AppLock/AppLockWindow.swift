//
//  AppLockWindow.swift
//  ownCloud
//
//  Created by Javier Gonzalez on 17/05/2018.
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

//Subclass that only allows the protrait mode
public class AppLockWindow: UIWindow {
	// MARK: - Show and hide animations
	public func showWindowAnimation(completion: (() -> Void)? = nil) {
		let height = self.bounds.height
		self.frame = CGRect(x: 0, y: height, width: self.frame.size.width, height: self.frame.size.height)

		UIView.transition(with: self, duration: 0.3, options: [], animations: {() -> Void in
			self.frame = CGRect(x: 0, y: 0, width: self.frame.size.width, height: self.frame.size.height)
		}, completion: {(_) in
			completion?()
		})
	}

	public func hideWindowAnimation(completion: (() -> Void)? = nil) {
		let height = self.bounds.height

		UIView.transition(with: self, duration: 0.3, options: [], animations: {() -> Void in
			self.frame = CGRect(x: 0, y: height, width: self.frame.size.width, height: self.frame.size.height)
		}, completion: {(_) in
			completion?()
		})
	}
}
