//
//  ResourceItemIcon.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 21.01.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

public class ResourceItemIcon: OCResource, OCViewProvider {
	public var iconName : String?

	public static let folder : ResourceItemIcon = ResourceItemIcon(iconName: "folder")
	public static let file : ResourceItemIcon = ResourceItemIcon(iconName: "file")
	public static let drive : ResourceItemIcon = ResourceItemIcon(iconName: "space")

	public static func iconFor(mimeType: String, fileName: String?) -> ResourceItemIcon {
		return ResourceItemIcon(iconName: OCItem.iconName(for: mimeType, fileName: fileName) ?? "file")
	}

	public convenience init(iconName: String, identifier: String? = nil) {

		self.init()

		self.type = .itemThumbnail
		self.identifier = identifier ?? "icon:\(iconName)"

		self.iconName = iconName
	}

	public func provideView(for size: CGSize, in context: OCViewProviderContext?, completion completionHandler: @escaping (UIView?) -> Void) {
		if let iconName = iconName, let vectorImage = Theme.shared.tvgImage(for: iconName) {
			OnMainThread {
				let vectorView = VectorImageView()

				vectorView.translatesAutoresizingMaskIntoConstraints = false
				vectorView.vectorImage = vectorImage

				completionHandler(vectorView)
			}
		} else {
			completionHandler(nil)
		}
	}
}
