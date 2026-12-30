//
//  DisableSpaceAction.swift
//  ownCloud
//
//  Created by Felix Schwarz on 15.12.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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
import ownCloudApp
import ownCloudAppShared

public class DisableSpaceAction : Action {
	override open class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.disablespace") }
	override open class var category : ActionCategory? { return .edit }
	override open class var name : String? { return OCLocalizedString("Disable space", nil) }
	override open class var locations : [OCExtensionLocationIdentifier]? { return [.moreFolder, .spaceAction] }

	// MARK: - Extension matching
	override open class func applicablePosition(forContext: ActionContext) -> ActionPosition {
		if let core = forContext.core, core.connectionStatus == .online, let drive = forContext.drive, drive.specialType == .space {
			if let shareActions = core.connection.shareActions(for: drive) {
				if shareActions.contains(.deletePermissions) {
					return .last
				}
			}
			if let userPermissions = core.connection.loggedInUser?.permissions, userPermissions.canDisableSpaces {
				return .last
			}
		}

		return .none
	}

	// MARK: - Action implementation
	override open func run() {
		guard let viewController = context.viewController, let drive = context.drive, let clientContext = context.clientContext else {
			self.completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		drive.disable(with: clientContext, completionHandler: { [weak self] error in
			if viewController is SpaceManagementViewController {
				// Dismiss SpaceManagementViewController if the action was triggered from there
				OnMainThread {
					viewController.dismiss(animated: true)
				}
			}
			self?.completed(with: error)
		})
	}

	override open class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(systemName: "stop.circle")?.withRenderingMode(.alwaysTemplate)
	}
}
