//
//  OCIssue+Extension.swift
//  ownCloud
//
//  Created by Felix Schwarz on 05.05.18.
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
import ownCloudSDK

public struct DisplayIssues {
	public var targetIssue : OCIssue //!< The issue to send the approve or decline message to
	public var displayLevel : OCIssueLevel //!< The issue level to be used for display
	public var displayIssues: [OCIssue] //!< The selection of issues to be used for display
	public var primaryCertificate : OCCertificate? //!< The first certificate found among the issues

	public func isAtLeast(level minLevel: OCIssueLevel) -> Bool {
		return displayLevel.rawValue >= minLevel.rawValue
	}
}

public extension OCIssue {
	func prepareForDisplay() -> DisplayIssues {
		var displayIssues: [OCIssue] = []
		var primaryCertificate: OCCertificate? = self.certificate

		switch self.type {
			case .group:
				if let filteredIssues = self.issuesWithLevelGreaterThanOrEqual(to: self.level) {
					displayIssues = filteredIssues
				}

				if let issues = self.issues {
					for issue in issues {
						if issue.type == .certificate {
							primaryCertificate = issue.certificate
							break
						}
					}
				}

			case .urlRedirection, .certificate, .error, .generic, .multipleChoice:
				displayIssues = [self]
		}

		return DisplayIssues(targetIssue: self, displayLevel: self.level, displayIssues: displayIssues, primaryCertificate: primaryCertificate)
	}
}
