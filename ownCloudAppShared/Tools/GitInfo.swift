//
//  GitInfo.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 05.05.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

public class GitInfo: NSObject {
	public var bundle: Bundle

	public lazy var lastCommit: String? = bundle.object(forInfoDictionaryKey: "LastGitCommit") as? String
	public lazy var tags: String? = bundle.object(forInfoDictionaryKey: "GitTags") as? String
	public lazy var branch: String? = bundle.object(forInfoDictionaryKey: "GitBranch") as? String
	public lazy var buildDate: String? = bundle.object(forInfoDictionaryKey: "BuildDate") as? String
	public lazy var versionInfo: String = {
		if showVerboseVersionInfo {
			return "\(tags ?? "untagged") - \(branch ?? "?")@\(lastCommit ?? "?")"
		}

		return "\(lastCommit ?? "?")"
	}()

	public lazy var isMainBranch: Bool = (branch == "master") || (branch == "main")
	public lazy var showVerboseVersionInfo: Bool = !isMainBranch || VendorServices.shared.showBetaWarning

	public init(bundle: Bundle) {
		self.bundle = bundle
	}

	public static var app = GitInfo(bundle: .main)
	public static var sdk = GitInfo(bundle: Bundle(for: OCCore.self))
}
