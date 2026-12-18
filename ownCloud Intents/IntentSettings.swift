//
//  IntentSettings.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 13.01.20.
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

import ownCloudApp
import ownCloudSDK

class IntentSettings: NSObject {
	static let shared = {
		IntentSettings()
	}()

	override init() {
		OCLicenseManager.shared.setupLicenseManagement()
	}

	var isEnabled : Bool {
		return (self.classSetting(forOCClassSettingsKey: .shortcutsEnabled) as? Bool) ?? true
	}

	@discardableResult
	func isLicensedFor(bookmark: OCBookmark, core: OCCore? = nil, completion: ((Bool) -> Void)? = nil) -> Bool {
		var environment : OCLicenseEnvironment? = core?.licenseEnvironment

		if environment == nil {
			environment = OCLicenseEnvironment(bookmark: bookmark)
		}

		if let environment = environment {
			if completion != nil {
				OCLicenseManager.shared.perform(afterCurrentlyPendingRefreshes: {
					completion?(OCLicenseManager.shared.authorizationStatus(forFeature: .shortcuts, in: environment) == .granted)
				})
			} else {
				// Take a shortcut (ha!) if the authorization status is granted
				if OCLicenseManager.shared.authorizationStatus(forFeature: .shortcuts, in: environment) == .granted {
					return true
				}

				// Make sure that pending refreshes have been carried out otherwise, so the result is actually conclusive
				let waitGroup = DispatchGroup()

				waitGroup.enter()

				OCLicenseManager.shared.perform(afterCurrentlyPendingRefreshes: {
					waitGroup.leave()
				})

				_ = waitGroup.wait(timeout: .now() + 3)

				return (OCLicenseManager.shared.authorizationStatus(forFeature: .shortcuts, in: environment) == .granted)
			}
		}

		return false
	}
}

// MARK: - OCClassSettings support
extension OCClassSettingsIdentifier {
	static let shortcuts = OCClassSettingsIdentifier("shortcuts")
}

extension OCClassSettingsKey {
	static let shortcutsEnabled = OCClassSettingsKey("enabled")
}

extension IntentSettings: OCClassSettingsSupport {
	static var classSettingsIdentifier: OCClassSettingsIdentifier = .shortcuts

	static func defaultSettings(forIdentifier identifier: OCClassSettingsIdentifier) -> [OCClassSettingsKey : Any]? {
		return [
			.shortcutsEnabled : true
		]
	}

	public static func classSettingsMetadata() -> [OCClassSettingsKey : [OCClassSettingsMetadataKey : Any]]? {
		return [
			.shortcutsEnabled : [
				.type 		: OCClassSettingsMetadataType.boolean,
				.description	: "Controls whether Shortcuts support is enabled.",
				.category	: "Shortcuts",
				.status		: OCClassSettingsKeyStatus.advanced
			]
		]
	}
}
