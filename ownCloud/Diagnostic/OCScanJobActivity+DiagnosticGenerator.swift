//
//  OCScanJobActivity+DiagnosticGenerator.swift
//  ownCloud
//
//  Created by Felix Schwarz on 01.08.20.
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

extension OCScanJobActivity : DiagnosticNodeGenerator {
	var isDiagnosticNodeGenerationAvailable : Bool {
		return DiagnosticManager.shared.enabled
	}

	func provideDiagnosticNode(for context: OCDiagnosticContext, completion: @escaping (OCDiagnosticNode?, DiagnosticViewController.Style) -> Void) {
		var diagnosticNodes : [OCDiagnosticNode] = []

		diagnosticNodes.append(OCDiagnosticNode.withLabel(OCLocalizedString("Completed update scans", nil), content: "\(self.completedUpdateJobs)"))
		diagnosticNodes.append(OCDiagnosticNode.withLabel(OCLocalizedString("Total update scans", nil), content: "\(self.totalUpdateJobs)"))

		completion(OCDiagnosticNode.withLabel(OCLocalizedString("Update Status", nil), children: diagnosticNodes), .flat)
	}
}
