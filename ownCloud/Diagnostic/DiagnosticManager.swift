//
//  DiagnosticManager.swift
//  ownCloud
//
//  Created by Felix Schwarz on 31.07.20.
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

extension OCClassSettingsIdentifier {
	static let diagnostics : OCClassSettingsIdentifier = OCClassSettingsIdentifier("diagnostics")
}

extension OCClassSettingsKey {
	static let diagnosticsEnabled : OCClassSettingsKey = OCClassSettingsKey("enabled")
}

class DiagnosticManager: NSObject, OCClassSettingsSupport, OCClassSettingsUserPreferencesSupport {
	// MARK: - Class settings support
	static var classSettingsIdentifier: OCClassSettingsIdentifier {
		return .diagnostics
	}

	static func defaultSettings(forIdentifier identifier: OCClassSettingsIdentifier) -> [OCClassSettingsKey : Any]? {
		return [
			.diagnosticsEnabled : false
		]
	}

	static func allowUserPreference(forClassSettingsKey key: OCClassSettingsKey) -> Bool {
		return true
	}

	public static func classSettingsMetadata() -> [OCClassSettingsKey : [OCClassSettingsMetadataKey : Any]]? {
		return [
			.diagnosticsEnabled : [
				.type 		: OCClassSettingsMetadataType.boolean,
				.description	: "Controls whether additional diagnostic options and information is available throughout the user interface.",
				.category	: "Diagnostics",
				.status		: OCClassSettingsKeyStatus.advanced
			]
		]
	}

	// MARK: - Shared instance
	static var shared = DiagnosticManager()

	// MARK: - Implementation
	var enabled : Bool {
		get {
			if let enabled = self.classSetting(forOCClassSettingsKey: .diagnosticsEnabled) as? Bool {
				return enabled
			}

			return false
		}

		set {
			DiagnosticManager.setUserPreferenceValue(newValue as NSSecureCoding, forClassSettingsKey: .diagnosticsEnabled)
		}
	}
}
