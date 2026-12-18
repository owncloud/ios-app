//
//  MediaUploadActivity.swift
//  ownCloud
//
//  Created by Michael Neuwert on 19.11.2019.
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

import ownCloudSDK

class MediaUploadActivity : OCActivity {

	var isCancelled: Bool {
		if let progress = self.progress {
			return progress.isCancelled
		}
		return false
	}

	init(identifier: String, assetCount:Int) {
		super.init(identifier: OCActivityIdentifier(rawValue: identifier))
		self.isCancellable = true
		self.localizedDescription = OCLocalizedString("Media import", nil)

		if assetCount <= 0 {
			self.progress = Progress.indeterminate()
		} else {
			self.progress = Progress(totalUnitCount: Int64(assetCount))
			self.updateStatusMessage()
		}
	}

	public func updateAfterSingleFinishedUpload() {
		guard let progress = self.progress else { return }
		guard progress.isIndeterminate == false else { return }

		self.progress?.completedUnitCount += 1
		self.updateStatusMessage()
	}

	// MARK: - Private helper methods

	private func updateStatusMessage() {
		if let progress = self.progress, progress.isIndeterminate == false {
			let total = progress.totalUnitCount
			let current = progress.completedUnitCount
			self.localizedStatusMessage = String(format: OCLocalizedString("%@ of %@", nil), "\(current)", "\(total)")
		}
	}
}
