//
//  OCSyncRecordActivity+DiagnosticGenerator.swift
//  ownCloud
//
//  Created by Felix Schwarz on 29.07.20.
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
import ownCloudAppShared

extension OCSyncRecordActivity : DiagnosticNodeGenerator {
	var isDiagnosticNodeGenerationAvailable : Bool {
		return DiagnosticManager.shared.enabled
	}

	func provideDiagnosticNode(for context: OCDiagnosticContext, completion: @escaping (OCDiagnosticNode?, DiagnosticViewController.Style) -> Void) {
		if let core = context.core {
			core.vault.database?.retrieveSyncRecord(forID: self.recordID, completionHandler: { [weak core] (_, error, syncRecord) in
				if error == nil {
					if let syncRecordDiagnosticNodes = syncRecord?.diagnosticNodes(with: context), let allPipelines = core?.connection.allHTTPPipelines {
						var diagnosticNodes = syncRecordDiagnosticNodes
						var pipelineNodes : [OCDiagnosticNode] = []

						for pipeline in allPipelines {
							let nodes = pipeline.diagnosticNodes(with: context)
							pipelineNodes.append(OCDiagnosticNode.withLabel(pipeline.identifier, children: nodes))
						}

						diagnosticNodes.append(OCDiagnosticNode.withLabel("HTTP Requests", children: pipelineNodes))

						completion(OCDiagnosticNode.withLabel("Sync Record \(syncRecord?.recordID ?? 0)", children: diagnosticNodes), .hierarchical)
					}
				} else {
					Log.error("Error retrieving syncRecord \(self.recordID): \(String(describing: error))")
					completion(nil, .hierarchical)
				}
			})
		} else {
			completion(nil, .hierarchical)
		}
	}
}
