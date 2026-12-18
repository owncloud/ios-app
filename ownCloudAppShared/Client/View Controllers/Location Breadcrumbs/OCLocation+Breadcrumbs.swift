//
//  OCLocation+Breadcrumbs.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 26.01.23.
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

public extension OCActionPropertyKey {
	static let location = OCActionPropertyKey(rawValue: "location")
}

public extension OCLocation {
	enum BreadcrumbAction {
		case open
		case reveal
		case auto
	}

	func displayName(in context: ClientContext?) -> String {
		return displayName(with: context?.core)
	}

	func displayName(with core: OCCore?) -> String {
		switch type {
			case .drive:
				if let core, let driveID, let drive = core.drive(withIdentifier: driveID, attachedOnly: false), let driveName = drive.name {
					return driveName
				}
				return OCLocalizedString("Space", nil)

			case .folder, .file:
				if driveID == nil, isRoot {
					// OC 10 root folder
					return OCLocalizedString("Files", nil)
				}

				if let lastPathComponent {
					return lastPathComponent
				}

			case .account:
				if let bookmarkUUID, let bookmark = OCBookmarkManager.shared.bookmark(for: bookmarkUUID) {
					return bookmark.displayName ?? bookmark.shortName
				}

			default: break
		}

		return ""
	}

	func displayIcon(in context: ClientContext?, forSidebar: Bool = false) -> UIImage? {
		return displayIcon(with: context?.core, forSidebar: forSidebar)
	}

	func displayIcon(with core: OCCore?, forSidebar: Bool = false) -> UIImage? {
		switch type {
			case .drive:
				if let core, let driveID, let drive = core.drive(withIdentifier: driveID, attachedOnly: false), let specialType = drive.specialType {
					switch specialType {
						case .personal:
							return OCSymbol.icon(forSymbolName: forSidebar ? "person" : "person.fill")

						case .shares:
							return OCSymbol.icon(forSymbolName: forSidebar ? "arrowshape.turn.up.left" : "arrowshape.turn.up.left.fill")

						default: break
					}
				}

				return OCSymbol.icon(forSymbolName: forSidebar ? "square.grid.2x2" : "square.grid.2x2.fill")

			case .folder:
				return OCSymbol.icon(forSymbolName: forSidebar ? "folder" : "folder.fill")

			case .file:
				return OCSymbol.icon(forSymbolName: forSidebar ? "doc" : "doc.fill")

			default: break
		}

		return nil
	}

	func breadcrumbs(in clientContext: ClientContext, includeServerName: Bool = true, includeDriveName: Bool = true, skipFiles: Bool = false, action breadcrumbAction: BreadcrumbAction = .open) -> [OCAction] {
		var breadcrumbs: [OCAction] = []
		var currentLocation = self
		var previousLocation: OCLocation?
		var effectiveIncludeServername = includeServerName

		func addCrumb(title: String?, icon: UIImage?, location: OCLocation? = nil) {
			var actionBlock: OCActionBlock?

			if let location {
				if location.type == .file, skipFiles {
					previousLocation = location
					return
				}

				actionBlock = { [weak clientContext, previousLocation] (action, options, completion) in
					if let context = (options?[.clientContext] as? ClientContext) ?? clientContext {
						var effectiveBreadcrumbAction: BreadcrumbAction = breadcrumbAction

						switch breadcrumbAction {
							case .open: break

							case .reveal:
								if let previousLocation {
									if previousLocation.type != .folder, previousLocation.type != .file {
										// Can only reveal files and folders
										effectiveBreadcrumbAction = .open
									}
								} else {
									if location.type != .file {
										// Only reveal top file, but not folder
										effectiveBreadcrumbAction = .open
									}
								}

							case .auto:
								if location.type == .file {
									effectiveBreadcrumbAction = .reveal
								} else {
									effectiveBreadcrumbAction = .open
								}
						}

						switch effectiveBreadcrumbAction {
							case .open:
								_ = (location as DataItemSelectionInteraction).openItem?(from: nil, with: context, animated: true, pushViewController: true, completion: { (success) in
									completion(success ? nil : NSError(ocError: .internal))
								})

							case .reveal:
								let revealLocation = previousLocation ?? location

								_ = (revealLocation as DataItemSelectionInteraction).revealItem?(from: nil, with: context, animated: true, pushViewController: true, completion: { success in
									completion(success ? nil : NSError(ocError: .internal))
								})

							case .auto: break
						}
					}
				}

				previousLocation = location
			}

			let action = OCAction(title: title ?? "?", icon: icon, action: actionBlock)
			action.properties[.location] = location

			breadcrumbs.insert(action, at: 0)
		}

//		// Include file
//		if currentLocation.type == .file {
//			addCrumb(title: currentLocation.displayName(in: clientContext), icon: currentLocation.displayIcon(in: clientContext), location: currentLocation)
//
//			if let parentLocation = currentLocation.parent {
//				currentLocation = parentLocation
//			}
//		}

		// Location in reverse
		if currentLocation.type == .folder || currentLocation.type == .file {
			while !currentLocation.isRoot, currentLocation.path != nil {
				if currentLocation.type == .folder || currentLocation.type == .file {
					addCrumb(title: currentLocation.displayName(in: clientContext), icon: currentLocation.displayIcon(in: clientContext), location: currentLocation)
				}

				if let parent = currentLocation.parent {
					currentLocation = parent
				} else {
					break
				}
			}
		}

		// Drive name
		if includeDriveName {
			var location: OCLocation?

			if let driveID = self.driveID {
				location = OCLocation(driveID: driveID, path: "/")
			} else {
				// avoid duplicate OC10 root breadcrumb when the server name is also included
				effectiveIncludeServername = true // alternative would be: location = .legacyRoot - but then there's Files /and/ the server name in the breadcrumbs if includeServername already == true; so for consistency, instead of a "Files" breadcrumb the server name is shown
			}

			if let location {
				addCrumb(title: location.displayName(in: clientContext), icon: location.displayIcon(in: clientContext), location: location)
			}
		}

		// Server name
		if let bookmark = clientContext.core?.bookmark, effectiveIncludeServername {
			addCrumb(title: bookmark.displayName ?? bookmark.shortName, icon: OCSymbol.icon(forSymbolName: "server.rack"), location: (self.driveID == nil) ? OCLocation.legacyRoot : nil)
		}

		return breadcrumbs
	}
}

extension OCLocation {
	static func composeSegments(breadcrumbs: [OCAction], in clientContext: ClientContext, segmentConfigurator: ((_ breadcrumb: OCAction, _ segment: SegmentViewItem) -> Void)? = nil) -> [SegmentViewItem] {
		var segments: [SegmentViewItem] = []

		for breadcrumb in breadcrumbs {
			if !segments.isEmpty {
				let seperatorSegment = SegmentViewItem(with: OCSymbol.icon(forSymbolName: "chevron.right"), style: .chevron)
				seperatorSegment.insets.leading = 0
				seperatorSegment.insets.trailing = 0
				segments.append(seperatorSegment)
			}
			
			let title = (breadcrumb.properties[.location] as? OCLocation) != nil ? breadcrumb.title.redacted() : breadcrumb.title

			let segment = SegmentViewItem(with: breadcrumb.icon, title: title, style: .plain, titleTextStyle: .footnote)

			if let segmentConfigurator {
				segmentConfigurator(breadcrumb, segment)
			}

			segments.append(segment)
		}

		segments.last?.titleTextWeight = .semibold
		segments.last?.gestureRecognizers = nil
		segments.last?.isAccessibilityElement = false

		segments.first?.insets.leading = 0
		segments.last?.insets.trailing = 0

		return segments
	}
}
