//
//  OCItem+Extension.swift
//  ownCloud
//
//  Created by Felix Schwarz on 13.04.18.
//  Copyright © 2018 ownCloud GmbH. All rights reserved.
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
import CoreServices
import UniformTypeIdentifiers

extension OCItem {

	public var isPlayable: Bool {
		guard let mime = self.mimeType else { return false }

		guard let uti = UTType(mimeType: mime) else {
			return false
		}

		return uti.conforms(to: .audiovisualContent)
	}

	static private let iconNamesByMIMEType : [String:String] = {
		var mimeTypeToIconMap: [String:String] = OCItem.mimeTypeToAliasesMap

		mimeTypeToIconMap.keys.forEach { mimeTypeKey in
			var mimeType : String? = mimeTypeToIconMap[mimeTypeKey]
			var referenceMIMEType : String? = mimeType

			while referenceMIMEType != nil {
				referenceMIMEType = mimeTypeToIconMap[referenceMIMEType!]

				if let validMIMEType = referenceMIMEType {
					mimeType = validMIMEType
				}
			}

			mimeTypeToIconMap[mimeTypeKey] = mimeType?.replacingOccurrences(of: "/", with: "-")
		}

		return mimeTypeToIconMap
	}()

	static private let iconMap: [String:[String:String]] = {
		if let iconMapURL = TVGImage.URL(forResource: "icon-map", withExtension: "json"),
		   let iconMapData = try? Data(contentsOf: iconMapURL),
		   let iconMap = try? JSONSerialization.jsonObject(with: iconMapData, options: []) as? [String:[String:String]] {
		   	return iconMap
		}
		return [:]
	}()

	static public let validIconNames : [String] = {
		if let tvgIconsFolderURL = TVGImage.tvgIconsFolderURL,
		   let tvgURLs = try? FileManager.default.contentsOfDirectory(at: tvgIconsFolderURL, includingPropertiesForKeys: nil, options: .skipsHiddenFiles) {
		   	return tvgURLs.compactMap { (url) in
				guard url.pathExtension == "tvg" else { return nil }
				return url.deletingPathExtension().lastPathComponent
			}
		}
		return []
	}()

	static public func validatedIconName(_ iconName: String?, withoutTypeMap: Bool = false) -> String? {
		guard let iconName else { return nil }

		if !withoutTypeMap, let byTypeMap = iconMap["by-type"] {
			if let iconNameForType = byTypeMap[iconName] {
				return (iconNameForType as NSString).deletingPathExtension as String
			}
		}

		if self.validIconNames.contains(iconName) {
			return iconName
		}

		return nil
	}

	static public func iconName(for mimeType: String?, fileName: String?) -> String? {
		var iconName : String?

		if let bySuffixMap = iconMap["by-suffix"], let suffix = (fileName as? NSString)?.pathExtension as? String {
			iconName = validatedIconName((bySuffixMap[suffix] as? NSString)?.deletingPathExtension as? String, withoutTypeMap: true)
		}

		if let mimeType, iconName == nil {
			iconName = validatedIconName(iconNamesByMIMEType[mimeType])
			if iconName == nil {
				let flatMIMEType = mimeType.replacingOccurrences(of: "/", with: "-")
				iconName = validatedIconName(flatMIMEType)
			}
			if iconName == nil {
				if let mimeCategory = mimeType.components(separatedBy: "/").first, mimeCategory != "application" {
					iconName = validatedIconName(mimeCategory)
				}
			}
		}

		return iconName
	}

	public var iconName : String? {
		var iconName = OCItem.iconName(for: self.mimeType, fileName: self.name)

		if iconName == nil {
			if self.type == .collection {
				if isRoot, driveID != nil {
					iconName = "space"
				} else {
					iconName = "folder"
				}
			} else {
				iconName = "file"
			}
		}

		return iconName
	}

	public var fileExtension : String? {
		return (self.name as NSString?)?.pathExtension
	}

	public var baseName : String? {
		return (self.name as NSString?)?.deletingPathExtension
	}

	public var sizeLocalized: String {
		return OCItem.byteCounterFormatter.string(fromByteCount: Int64(self.size))
	}

	public func driveQuotaLocalized(core: OCCore?) -> String {
		if let driveID, let drive = core?.drive(withIdentifier: driveID, attachedOnly: true), let quota = drive.quota, let quotaBytesRemaining = quota.remaining, let quotaBytesTotal = quota.total {
			return OCLocalizedFormat("{{freeSpace}} of {{totalSpace}} available", [
				"freeSpace" : OCItem.byteCounterFormatter.string(fromByteCount: quotaBytesRemaining.int64Value),
				"totalSpace" : OCItem.byteCounterFormatter.string(fromByteCount: quotaBytesTotal.int64Value)
			])
		}
		return sizeLocalized
	}

	public var lastModifiedLocalized: String {
		guard let lastModified = self.lastModified else { return "" }

		return OCItem.dateFormatter.string(from: lastModified)
	}

	public var lastModifiedLocalizedCompact: String {
		guard let lastModified = self.lastModified else { return "" }

		return OCItem.compactDateFormatter.string(from: lastModified)
	}

	public var lastModifiedLocalizedAccessible: String {
		guard let lastModified = self.lastModified else { return "" }

		return OCItem.accessibilityDateFormatter.string(from: lastModified)
	}

	static private let byteCounterFormatter: ByteCountFormatter = {
		let byteCounterFormatter = ByteCountFormatter()
		byteCounterFormatter.allowsNonnumericFormatting = false
		return byteCounterFormatter
	}()

	static public let dateFormatter: DateFormatter = {
		let dateFormatter: DateFormatter =  DateFormatter()
		dateFormatter.timeStyle = .short
		dateFormatter.dateStyle = .medium
		dateFormatter.locale = Locale.current
		dateFormatter.doesRelativeDateFormatting = true
		return dateFormatter
	}()

	static public let compactDateFormatter: DateFormatter = {
		let dateFormatter: DateFormatter =  DateFormatter()
		dateFormatter.timeStyle = .short
		dateFormatter.dateStyle = .short
		dateFormatter.locale = Locale.current
		dateFormatter.doesRelativeDateFormatting = true
		return dateFormatter
	}()

	static public let accessibilityDateFormatter: DateFormatter = {
		let dateFormatter: DateFormatter =  DateFormatter()
		dateFormatter.timeStyle = .short
		dateFormatter.dateStyle = .long
		dateFormatter.locale = Locale.current
		dateFormatter.doesRelativeDateFormatting = true
		return dateFormatter
	}()

	public var sharedByPublicLink : Bool {
		if self.shareTypesMask.contains(.link) {
			return true
		}
		return false
	}

	public var isShared : Bool {
		if self.shareTypesMask.isEmpty {
			return false
		}
		return true
	}

	public var sharedByUserOrGroup : Bool {
		if self.shareTypesMask.contains(.userShare) || self.shareTypesMask.contains(.groupShare) || self.shareTypesMask.contains(.remote) {
			return true
		}
		return false
	}

	public func shareRootItem(from core: OCCore) -> OCItem? {
		var shareRootItem : OCItem?

		if self.isSharedWithUser {
			shareRootItem = self

			let waitSemaphore = DispatchSemaphore(value: 0)

			// Wrap all requests into a single transaction to consolidate lookups
			// and avoid having to wait for available time multiple time, accumulating
			// idle/waiting time
			core.vault.database?.performBatchUpdates({ (database) -> Error? in
				var parentPath = self.path?.parentPath
				var lastParentPath = parentPath

				repeat {
					lastParentPath = parentPath

					database?.retrieveCacheItems(at: OCLocation(driveID: self.driveID, path: parentPath), itemOnly: true, completionHandler: { (_, error, _, items) in
						if error == nil, let parentItem = items?.first {
							parentPath = parentItem.path

							if parentItem.isSharedWithUser {
								shareRootItem = parentItem
							} else {
								parentPath = nil
							}
						} else {
							parentPath = nil
						}
					})
				} while ((parentPath != nil) && (lastParentPath != parentPath) && (parentPath != "/"))

				waitSemaphore.signal()

				return nil
			}, completionHandler: nil)

			waitSemaphore.wait()
		}

		return shareRootItem
	}

	public func parentItem(from core: OCCore, completionHandler: ((_ error: Error?, _ parentItem: OCItem?) -> Void)? = nil) -> OCItem? {
		var parentItem : OCItem?

		if let parentItemLocalID = self.parentLocalID {
			var waitSemaphore : DispatchSemaphore?

			if completionHandler == nil {
				waitSemaphore = DispatchSemaphore(value: 0)
			}

			core.retrieveItemFromDatabase(forLocalID: parentItemLocalID) { (error, _, item) in
				if parentItem == nil, let parentLocation = self.location?.parent {
					parentItem = try? core.cachedItem(at: parentLocation)
				}

				if completionHandler == nil {
					parentItem = item
				} else {
					completionHandler?(error, item)
				}
				waitSemaphore?.signal()
			}

			waitSemaphore?.wait()
		}

		return parentItem
	}

	public func displaysDifferent(than item: OCItem?, in core: OCCore? = nil) -> Bool {
		guard let item = item else {
			return true
		}

		return (
			// Different item
			(item.localID != localID) ||

			// Content deemed different
			contentDifferent(than: item, in: core) ||

			// File name differs
			(item.name != name) ||

			// Upload/Download status differs
			(item.syncActivity != syncActivity) ||
			(item.activeSyncRecordIDs != activeSyncRecordIDs) ||

			// Cloud status differs
			(item.cloudStatus != cloudStatus) ||

			// Available offline status differs
			(item.downloadTriggerIdentifier != downloadTriggerIdentifier) ||
			(core?.availableOfflinePolicyCoverage(of: item) != core?.availableOfflinePolicyCoverage(of: self)) ||

			// Sharing attributes differ
			(item.shareTypesMask != shareTypesMask) ||
			(item.permissions != permissions) // these contain sharing info, too
		)
	}

	public func contentDifferent(than item: OCItem?, in core: OCCore? = nil) -> Bool {
		guard let item = item else {
			return true
		}

		return (
			// Different item
			(item.localID != localID) ||

			// File contents (and therefore likely metadata) differs
			(item.itemVersionIdentifier != itemVersionIdentifier) 		|| // remote item
			(item.localCopyVersionIdentifier != localCopyVersionIdentifier) || // local copy

			// Size differs
			(item.size != size)
		)
	}
}
