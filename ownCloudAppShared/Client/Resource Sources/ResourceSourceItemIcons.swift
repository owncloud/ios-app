//
//  ResourceSourceItemIcons.swift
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

public class ResourceSourceItemIcons: OCResourceSource {
	static public let identifier : OCResourceSourceIdentifier = OCResourceSourceIdentifier(rawValue: "app.item-icons")

	public override var identifier: OCResourceSourceIdentifier {
		return ResourceSourceItemIcons.identifier
	}

	public override var type: OCResourceType {
		return .itemThumbnail
	}

	public override func priority(forType type: OCResourceType) -> OCResourceSourcePriority {
		return .instant
	}

	public override func quality(for request: OCResourceRequest) -> OCResourceQuality {
		return .fallback
	}

	public override func provideResource(for request: OCResourceRequest, resultHandler: @escaping OCResourceSourceResultHandler) {
		if let thumbnailRequest = request as? OCResourceRequestItemThumbnail,
		   let iconName = thumbnailRequest.item.iconName {
			let resource = ResourceItemIcon(request: request)

			resource.iconName = iconName
			resource.mimeType = "image/tvg"
			resource.quality = .fallback

			resultHandler(nil, resource)
		} else {
			resultHandler(nil, nil)
		}
	}
}
