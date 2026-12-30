//
//  BrowserNavigationBookmark+AccountController.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 09.02.23.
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

public extension BrowserNavigationBookmark {
	var representationSideBarItemRef: OCDataItemReference? {
		return representationSideBarItemRefs?.first
	}

	var representationSideBarItemRefs: [OCDataItemReference]? {
		// Returns the OCDataItemReference of the sidebar item that best represents the BrowserNavigationBookmark
		var itemRefs: [OCDataItemReference] = []

		func composedItemRef(for specialItem: AccountController.SpecialItem) -> OCDataItemReference {
			return ":B:\(bookmarkUUID?.uuidString ?? ""):I:\(specialItem.rawValue)" as NSString
		}

		switch type {
			case .dataItem:
				if let savedSearchUUID = savedSearch?.uuid {
					// OCSavedSearch.uuid
					itemRefs.append(savedSearchUUID as NSString)
				}

				if let sidebarItemUUID = sidebarItem?.uuid {
					// OCSidebarItem.uuid
					itemRefs.append(sidebarItemUUID as NSString)
				}

				if let driveID = location?.driveID as? NSString {
					// Respective driveID (OCDrive.dataItemReference)
					if let bookmarkUUID,
					   let spacesFolderID = BrowserNavigationBookmark(type: .specialItem, bookmarkUUID: bookmarkUUID, specialItem: .spacesFolder).representationSideBarItemRef {
					   	// Provide spaces folder as fallback 
						itemRefs.append(contentsOf: [driveID, spacesFolderID])
					} else {
						itemRefs.append(contentsOf: [driveID])
					}
				} else if let locationItemRef = location?.dataItemReference {
					// OCLocation.dataItemReference
					// Legacy account (for lack of drives)
					let rootLocation = OCLocation.legacyRoot
					rootLocation.bookmarkUUID = bookmarkUUID

					itemRefs.append(contentsOf: [locationItemRef, rootLocation.dataItemReference])
				}

			case .specialItem:
				if let specialItem {
					itemRefs.append(composedItemRef(for: specialItem))

					switch specialItem {
						case .sharedByMe, .sharedWithMe, .sharedByLink:
							itemRefs.append(composedItemRef(for: .sharingFolder))

						default: break
					}
				}

			default: break
		}

		return itemRefs.count > 0 ? itemRefs : nil
	}
}
