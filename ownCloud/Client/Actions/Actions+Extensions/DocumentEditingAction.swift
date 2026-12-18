//
//  DocumentEditingAction.swift
//  ownCloud
//
//  Created by Matthias Hühne on 21/01/2020.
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

import ownCloudSDK
import ownCloudAppShared
import QuickLook

@available(iOS 13.0, *)
class DocumentEditingAction : Action {
	override class var identifier : OCExtensionIdentifier? { return OCExtensionIdentifier("com.owncloud.action.markup") }
	override class var category : ActionCategory? { return .normal }
	override class var name : String? { return OCLocalizedString("Markup", nil) }
	override class var keyCommand : String? { return "E" }
	override class var keyModifierFlags: UIKeyModifierFlags? { return [.command] }
	override class var locations : [OCExtensionLocationIdentifier]? { return [.moreItem, .moreDetailItem, .moreFolder, .keyboardShortcut, .contextMenuItem, .accessibilityCustomAction] }
	class var supportedMimeTypes : [String] { return ["image", "pdf"] }
	class var excludedMimeTypes : [String] { return ["image/x-dcraw", "image/heic", "image/gif"] }
	override class var licenseRequirements: LicenseRequirements? { return LicenseRequirements(feature: .documentMarkup) }

	// MARK: - Extension matching
	override class func applicablePosition(forContext: ActionContext) -> ActionPosition {
		if let core = forContext.core, forContext.items.count == 1, forContext.items.contains(where: {$0.type == .file && ($0.permissions.contains(.writable) || $0.parentItem(from: core)? .permissions.contains(.createFile) == true)}) {
			if let item = forContext.items.first, let mimeType = item.mimeType {
				if supportedMimeTypes.filter({
					if mimeType.contains($0) {
						if excludedMimeTypes.filter({
							return mimeType.contains($0)
						}).count == 0 {
							return true
						}
					}

					return false
				}).count > 0 {
					return .middle
				}
			}
		}

		// Examine items in context
		return .none
	}

	// MARK: - Action implementation
	override func run() {
		guard context.items.count > 0, let hostViewController = context.viewController, let core = self.core else {
			self.completed(with: NSError(ocError: .insufficientParameters))
			return
		}

		guard self.proceedWithLicensing(from: hostViewController) else {
			return
		}

		let hudViewController = DownloadItemsHUDViewController(core: core, downloadItems: context.items) { [weak hostViewController] (error, files) in
			if let error = error {
				if (error as NSError).isOCError(withCode: .cancelled) {
					return
				}

				let appName = VendorServices.shared.appName
				let alertController = ThemedAlertController(with: OCLocalizedString("Cannot connect to ", nil) + appName, message: appName + OCLocalizedString(" couldn't download file(s)", nil), okLabel: OCLocalizedString("OK", nil), action: nil)

				hostViewController?.present(alertController, animated: true)
			} else {
				guard let files = files, files.count > 0, let viewController = hostViewController else { return }
				if let fileURL = files.first?.url, let item = self.context.items.first {

					if QLPreviewController.canPreview(fileURL as QLPreviewItem) {
						let editDocumentViewController = EditDocumentViewController(with: fileURL, item: item, core: self.core)
						let navigationController = ThemeNavigationController(rootViewController: editDocumentViewController)

						editDocumentViewController.pdfViewController = hostViewController as? PDFViewerViewController
						editDocumentViewController.isModalInPresentation = true // prevent dismissal via pinch gesture
						navigationController.modalPresentationStyle = .overFullScreen
						viewController.present(navigationController, animated: true)
					} else {
						let alertController = ThemedAlertController(with: OCLocalizedString("Markup", nil), message: OCLocalizedString("File couldn't be opened", nil), okLabel: OCLocalizedString("OK", nil), action: nil)

						hostViewController?.present(alertController, animated: true)
					}
				}
			}
		}

		hudViewController.presentHUDOn(viewController: hostViewController)

		self.completed()
	}

	override class func iconForLocation(_ location: OCExtensionLocationIdentifier) -> UIImage? {
		return UIImage(systemName: "pencil.tip.crop.circle")?.withRenderingMode(.alwaysTemplate)
	}
}
