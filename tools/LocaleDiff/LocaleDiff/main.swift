//
//  main.swift
//  LocaleDiff
//
//  Created by Felix Schwarz on 07.10.22.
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

import Foundation

if CommandLine.argc < 2 {
	print("LocaleDiff [base Localizable.strings] [translated Localizable.strings] …")
} else {
	let arguments = CommandLine.arguments
	var argIdx = 1

	while argIdx+1 < CommandLine.argc {
		let baseStringsURL = URL(fileURLWithPath: arguments[argIdx])
		let translatedStringsURL = URL(fileURLWithPath: arguments[argIdx+1])

		if let baseStringsData = try? Data(contentsOf: baseStringsURL),
		   let baseStringsDict = try? PropertyListSerialization.propertyList(from: baseStringsData, format: nil) as? [String:String],
		   let translatedStringsData = try? Data(contentsOf: translatedStringsURL),
		   let translatedStringsDict = try? PropertyListSerialization.propertyList(from: translatedStringsData, format: nil) as? [String:String] {
			let baseKeys = Set<String>(baseStringsDict.keys)
			let translatedKeys = Set<String>(translatedStringsDict.keys)

			let superfluousKeys = translatedKeys.subtracting(baseKeys)
			let untranslatedKeys = baseKeys.subtracting(translatedKeys)

			if !superfluousKeys.isEmpty {
				print("⛔️ Superfluous keys in \(translatedStringsURL.path):")

				for superfluousKey in superfluousKeys {
					print("- \(superfluousKey)")
				}
			}

			if !untranslatedKeys.isEmpty {
				print("⚠️ Untranslated keys in \(translatedStringsURL.path):")

				for untranslatedKey in untranslatedKeys {
					let translationTemplate = "\"\(untranslatedKey.replacingOccurrences(of: "\"", with: "\\\""))\""

					print("\(translationTemplate) = \(translationTemplate);")
				}
			}
		}

		argIdx += 2
	}
}
