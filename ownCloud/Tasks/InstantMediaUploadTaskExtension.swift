//
//  InstantMediaUploadTaskExtension.swift
//  ownCloud
//
//  Created by Michael Neuwert on 24.07.2019.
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

import Foundation
import ownCloudSDK
import ownCloudAppShared
import Photos
import UserNotifications

class InstantMediaUploadTaskExtension : ScheduledTaskAction {

	enum MediaType {
		case images, videos, imagesAndVideos
	}

	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.instant_media_upload") }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.appDidComeToForeground, .appDidBecomeBackgrounded, .appBackgroundFetch] }
	override class var features : [String : Any]? { return [ FeatureKeys.photoLibraryChanged : true] }

	private var uploadDirectoryTracking: OCCoreItemTracking?

	override func run(background:Bool) {
		Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Task started")

		guard let userDefaults = OCAppIdentity.shared.userDefaults else { return }

		var enqueuedAssetCount = 0

		if  userDefaults.instantUploadPhotos == true {
			if let location = userDefaults.instantPhotoUploadLocation, let bookmarkUUID = location.bookmarkUUID {
				if let bookmark = OCBookmarkManager.shared.bookmark(for: bookmarkUUID) {
					enqueuedAssetCount += uploadPhotoAssets(for: bookmark, at: location)
				}
			} else {
				Log.warning(tagged: ["INSTANT_MEDIA_UPLOAD"], "Instant photo upload enabled, but bookmark or path not configured")
			}
		}

		if  userDefaults.instantUploadVideos == true {
			if let location = userDefaults.instantVideoUploadLocation, let bookmarkUUID = location.bookmarkUUID {
				if let bookmark = OCBookmarkManager.shared.bookmark(for: bookmarkUUID) {
					enqueuedAssetCount += uploadVideoAssets(for: bookmark, at: location)
				}
			} else {
				Log.warning(tagged: ["INSTANT_MEDIA_UPLOAD"], "Instant video upload enabled, but bookmark or path not configured")
			}
		}

		if enqueuedAssetCount > 0 && userDefaults.backgroundMediaUploadsNotificationsEnabled {

			let title = OCLocalizedString("Media Upload", nil)
			let body = String(format: OCLocalizedString("Scheduled upload of %ld media assets", nil), enqueuedAssetCount)
			UNUserNotificationCenter.postLocalNotification(with: "com.ownloud.instant-media-upload-notification", title: title, body: body)
		}

		Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Task finished")
	}

	private func uploadPhotoAssets(for bookmark:OCBookmark, at targetLocation: OCLocation) -> Int {
		guard let userDefaults = OCAppIdentity.shared.userDefaults else { return 0 }

		var photoAssets = [PHAsset]()

        Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Fetching images created after \(String(describing: userDefaults.instantUploadPhotosAfter))")

		// Add photo assets
		if let uploadPhotosAfter = userDefaults.instantUploadPhotosAfter {
			let fetchResult = PHAsset.fetchAssetsFromCameraRoll(with: [.image], createdAfter: uploadPhotosAfter)
			if fetchResult != nil {
				fetchResult!.enumerateObjects({ (asset, _, _) in
					photoAssets.append(asset)
				})
			}
		}

		Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Importing \(photoAssets.count) photo assets")

		if photoAssets.count > 0 {
			MediaUploadQueue.shared.addUploads(Array(photoAssets), for: bookmark, at: targetLocation)
			userDefaults.instantUploadPhotosAfter = photoAssets.last?.creationDate
            Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Last added photo asset modification date: \(String(describing: userDefaults.instantUploadPhotosAfter))")
		}

		return photoAssets.count
	}

	private func uploadVideoAssets(for bookmark:OCBookmark, at targetLocation: OCLocation) -> Int {
		guard let userDefaults = OCAppIdentity.shared.userDefaults else { return 0 }

		var videoAssets = [PHAsset]()

        Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Fetching videos created after \(String(describing: userDefaults.instantUploadVideosAfter))")

		// Add video assets
		if let uploadVideosAfter = userDefaults.instantUploadVideosAfter {
			let fetchResult = PHAsset.fetchAssetsFromCameraRoll(with: [.video], createdAfter: uploadVideosAfter)
			if fetchResult != nil {
				fetchResult!.enumerateObjects({ (asset, _, _) in
					videoAssets.append(asset)
				})
			}
		}

		Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Importing \(videoAssets.count) video assets")

		if videoAssets.count > 0 {
			MediaUploadQueue.shared.addUploads(videoAssets, for: bookmark, at: targetLocation)
			userDefaults.instantUploadVideosAfter = videoAssets.last?.creationDate
            Log.debug(tagged: ["INSTANT_MEDIA_UPLOAD"], "Last added video asset modification date: \(String(describing: userDefaults.instantUploadPhotosAfter))")
		}

		return videoAssets.count
	}

}
