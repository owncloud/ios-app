//
//  AppStateActionGoToPersonalFolder.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 14.02.23.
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

public class AppStateActionGoToPersonalFolder: AppStateAction {
	public init(children: [AppStateAction]? = nil) {
		super.init(with: children)
	}

	override open class var supportsSecureCoding: Bool {
		return true
	}

	public required init?(coder: NSCoder) {
		super.init(coder: coder)
	}

	var drivesSubscription: OCDataSourceSubscription?

	override public func perform(in clientContext: ClientContext, completion: @escaping AppStateAction.Completion) {
		if let core = clientContext.core {
			if core.useDrives {
				if let personalDrive = core.drives.first(where: { drive in
					drive.specialType == .personal
				}) {
					open(location: personalDrive.rootLocation, in: clientContext, completion: completion)
				} else {
					completion(NSError(ocError: .itemNotFound), clientContext)
				}
			} else {
				open(location: OCLocation.legacyRoot, in: clientContext, completion: completion)
			}
		}
	}

	func open(location: OCLocation, in clientContext: ClientContext, completion: @escaping AppStateAction.Completion) {
		OnMainThread {
			_ = location.openItem(from: nil, with: clientContext, animated: false, pushViewController: true, completion: { _ in
				completion(nil, clientContext)
			})
		}
	}
}

public extension AppStateAction {
	static func goToPersonalFolder(children: [AppStateAction]? = nil) -> AppStateActionGoToPersonalFolder {
		return AppStateActionGoToPersonalFolder(children: children)
	}
}
