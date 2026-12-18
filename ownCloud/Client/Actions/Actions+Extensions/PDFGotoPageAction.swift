//
//  PDFGoToPageAction.swift
//  ownCloud
//
//  Created by Matthias Hühne on 17/03/2021.
//  Copyright © 2021 ownCloud GmbH. All rights reserved.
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
import ownCloudAppShared

class PDFGoToPageAction : Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.pdfpage") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String? { return OCLocalizedString("Go to page", nil) }
	override class var keyCommand : String? { return "G" }
	override class var keyModifierFlags: UIKeyModifierFlags? { return [.command] }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.moreDetailItem, .keyboardShortcut] }

	// MARK: - Extension matching
	override class func applicablePosition(forContext: ActionContext) -> ActionPosition {
		if forContext.items.count == 1, ((forContext.viewController as? PDFViewerViewController) != nil) {
			return .first
		}

		return .none
	}

	// MARK: - Action implementation
	override func run() {
		guard context.items.count > 0, let viewController = context.viewController as? PDFViewerViewController else {
			self.completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		viewController.goToPage()
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(systemName: "arrow.up.doc")?.withRenderingMode(.alwaysTemplate)
	}
}
