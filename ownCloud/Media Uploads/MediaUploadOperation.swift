//
//  MediaUploadOperation.swift
//  ownCloud
//
//  Created by Michael Neuwert on 26.05.20.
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

import Foundation
import Photos
import ownCloudSDK
import ownCloudAppShared
import ownCloudApp

class MediaUploadOperation : Operation {

	private weak var core: OCCore?
	private var mediaUploadJob: MediaUploadJob
	private var assetId: String
	private var itemTracking : OCCoreItemTracking?
	private var didImportAsset : Bool = false

	// Session object to enque uploads in file provider extension
	private var fpSession: OCFileProviderServiceSession?

	init(core:OCCore, mediaUploadJob:MediaUploadJob, assetId:String) {
		self.core = core
		self.mediaUploadJob = mediaUploadJob
		self.assetId = assetId

		// Disable FileProvider usage due to XPC / stability issues
		// if let vault = self.core?.vault {
		// 	self.fpSession = OCFileProviderServiceSession(vault: vault)
		// }
	}

	override func main() {

		guard let core = self.core else {
			return
		}

		// Skip jobs for which local item IDs are valid and known in the scope of the current bookmark
		if let localID = mediaUploadJob.scheduledUploadLocalID {
			if let existingItem = self.findItem(for: localID as String) {
				// If item is found and it's not a placeholder, upload was finished
				if existingItem.isPlaceholder == false {
					// Now upload is done and the job can be removed completely
					if let itemLocation = existingItem.location {
						removeUploadJob(with: itemLocation)
					}
				}
				// Otherwise if isPlaceholder property is true, then upload is still ongoing, just skip it here
				return
			}
		}

		// Cancellation checkpoint #1
		if self.isCancelled {
			return
		}

		// Make sure that we have valid upload path
		guard let targetLocation = mediaUploadJob.targetLocation else { return }

		// Make sure that valid PHAsset is existing
		guard let asset = self.fetchAsset(with: assetId) else {
			// Otherwise remove the job
			removeUploadJob(with: targetLocation)
			return
		}

		// Cancellation checkpoint #2
		if self.isCancelled {
			return
		}

		let importGroup = DispatchGroup()
		var importGroupLeaveOnce : DispatchGroup? = importGroup

		// Track the target path
		importGroup.enter()

		self.itemTracking = core.trackItem(at: targetLocation, trackingHandler: { (error, item, isInitial) in
			let importGroup = importGroupLeaveOnce
			importGroupLeaveOnce = nil

			defer {
				importGroup?.leave()
			}

			if let error = error {
				Log.error("Error resolving media import target location \(targetLocation): \(error)")
				return
			}

			if isInitial {
				self.itemTracking = nil
			}

			guard let item = item else {
				return
			}

			// Cancellation checkpoint #3
			if self.isCancelled {
				return
			}

			// Ensure the asset of the import is only run once
			if !self.didImportAsset {
				self.didImportAsset = true

				// Perform asset import
				if let itemLocalId = self.importAsset(asset: asset, with: core, at: item, uploadCompletion: {
					// Import successful
					self.removeUploadJob(with: targetLocation)
				}) {
					// Update media upload storage object
					core.bookmark.modifyMediaUploadStorage { (storage) in
						storage.update(localItemID: itemLocalId, assetId: self.assetId, targetLocation: targetLocation)
						return storage
					}
				}
			}
		})

		importGroup.wait()
	}

	// MARK: - Private helpers

	private func removeUploadJob(with targetLocation: OCLocation) {
		core?.bookmark.modifyMediaUploadStorage { (storage) -> MediaUploadStorage in
			storage.removeJob(with: self.assetId, targetLocation: targetLocation)
			return storage
		}
	}

	private func findItem(for localID:String) -> OCItem? {
		guard let core = self.core else { return nil }
		guard let database = core.vault.database else { return nil }
		var foundItem: OCItem?

		let semaphore = DispatchSemaphore(value: 0)

		database.retrieveCacheItem(forLocalID: localID, completionHandler: { (_, _, _, item) in
			foundItem = item
			semaphore.signal()
		})

		semaphore.wait()

		return foundItem
	}

	private func fetchAsset(with assetID:String) -> PHAsset? {
		let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [assetID], options: nil)
		if fetchResult.count > 0 {
			return fetchResult.object(at: 0)
		}
		return nil
	}

	private func importAsset(asset:PHAsset, with core:OCCore, at rootItem:OCItem, uploadCompletion: @escaping () -> Void) -> OCLocalID? {

		// Determine the list of preferred media formats
		var utisToConvert = [String]()
		var preserveOriginalNames = false
		var preferredResourceTypes = [PHAssetResourceType]()

		if let userDefaults = OCAppIdentity.shared.userDefaults {
			if userDefaults.convertHeic {
				utisToConvert.append(AVFileType.heic.rawValue)
			}
			if userDefaults.convertVideosToMP4 {
				utisToConvert.append(AVFileType.mov.rawValue)
			}
			preserveOriginalNames = userDefaults.preserveOriginalMediaFileNames

			if userDefaults.preferOriginalPhotos {
				preferredResourceTypes.append(.photo)
			}

			if userDefaults.preferRawPhotos {
				preferredResourceTypes.append(.alternatePhoto)
			}

			if userDefaults.preferOriginalVideos {
				preferredResourceTypes.append(.video)
			}
		}

		if let result = asset.upload(with: core,
									 with: fpSession,
									 at: rootItem,
									 utisToConvert: utisToConvert,
									 preferredResourceTypes: preferredResourceTypes,
									 preserveOriginalName: preserveOriginalNames,
									 progressHandler: nil,
									 uploadCompleteHandler: {
			uploadCompletion()
		}) {
			if let error = result.1 {
				Log.error("Asset upload failed with error \(error)")
			}

			return result.0
		}

		return nil
	}
}
