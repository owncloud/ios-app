//
//  ThemeWindow.swift
//  ownCloud
//
//  Created by Felix Schwarz on 28.08.19.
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

public class ThemeWindow : UIWindow {
	// MARK: - Theme window list
	static let themeWindowListChangedNotification: NSNotification.Name = NSNotification.Name(rawValue: "ThemeWindowListChanged")
	static private let _themeWindows : NSHashTable<ThemeWindow> = NSHashTable<ThemeWindow>.weakObjects()

	public var themeWindowInForeground : Bool = false

	private static func addThemeWindow(_ window: ThemeWindow) {
		OCSynchronized(self) {
			_themeWindows.add(window)
		}
		NotificationCenter.default.post(name: ThemeWindow.themeWindowListChangedNotification, object: nil, userInfo: nil)
	}

	private static func removeThemeWindow(_ window: ThemeWindow) {
		OCSynchronized(self) {
			_themeWindows.remove(window)
		}
		NotificationCenter.default.post(name: ThemeWindow.themeWindowListChangedNotification, object: nil, userInfo: nil)
	}

	static var themeWindows : [ThemeWindow] {
		var themeWindows : [ThemeWindow] = []

		OCSynchronized(self) {
			themeWindows = _themeWindows.allObjects
		}

		return themeWindows
	}

	static var frontmostThemeWindow : ThemeWindow? {
		var themeWindow : ThemeWindow?

		OCSynchronized(self) {
			let themeWindows = _themeWindows.allObjects

			for checkWindow in themeWindows {
				if checkWindow.themeWindowInForeground {
					themeWindow = checkWindow
				}
			}
		}

		return themeWindow
	}

	// MARK: - Lifecycle
	override public init(frame: CGRect) {
		super.init(frame: frame)

		ThemeWindow.addThemeWindow(self)
	}

	override public init(windowScene: UIWindowScene) {
		super.init(windowScene: windowScene)

		ThemeWindow.addThemeWindow(self)
	}

	required public init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	deinit {
		ThemeWindow.removeThemeWindow(self)
	}

	// MARK: - Theme change detection
	public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		super.traitCollectionDidChange(previousTraitCollection)

		if self.traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
			ThemeStyle.considerAppearanceUpdate()
		}
	}
}
