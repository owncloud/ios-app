//
//  MetadataDocumentationTests.swift
//  ownCloudTests
//
//  Created by Felix Schwarz on 02.11.20.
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

import XCTest
import ownCloudSDK
import ownCloudAppShared

class MetadataDocumentationTests: XCTestCase {
	func testUpdateConfigurationJSONFromMetadata() throws {
	 	let sdkDocsURL = Bundle(for: type(of: self)).url(forResource: "class-settings-sdk", withExtension: nil)

		let docDict = OCClassSettings.shared.documentationDictionary(options: [
			.onlyJSONTypes : true,
			.externalDocumentationFolders : [ sdkDocsURL ]
		])

		guard let jsonData = try? JSONSerialization.data(withJSONObject: docDict, options: [.prettyPrinted, .sortedKeys, .fragmentsAllowed, .withoutEscapingSlashes]) else {
			XCTFail("Failed encoding documentation dictionary as JSON")
			return
		}

		if let jsonString = String(data: jsonData, encoding: .utf8) {
			Log.debug("Generated JSON:")
			Log.debug("\(jsonString)")

			if let jsonPath = ProcessInfo.processInfo.environment["OC_SETTINGS_DOC_JSON"] {
				Log.debug("Writing to \(jsonPath)")
				try? jsonData.write(to: URL(fileURLWithPath: jsonPath), options: .atomicWrite)
			} else {
				Log.debug("No JSON destination found")
			}
		}
	}
}
