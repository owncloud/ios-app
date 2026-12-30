//
//  ImageDisplayViewController.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 17/10/2018.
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
import ownCloudAppShared

class ImageDisplayViewController : DisplayViewController {

	private let max_zoom_divider: CGFloat = 3.0
	private let activityIndicatorHeight: CGFloat = 50.0

	private let serialQueue: DispatchQueue = DispatchQueue(label: "decode queue")

	// MARK: - Instance variables
	var scrollView: ImageScrollView?

	var activityIndicatorView: UIActivityIndicatorView = {
		let activityIndicator = UIActivityIndicatorView(style: .medium)
		activityIndicator.translatesAutoresizingMaskIntoConstraints = false
		return activityIndicator
	}()

	// MARK: - Gesture recognizers
	var tapToZoomGestureRecognizer : UITapGestureRecognizer!
	var showHideBarsTapGestureRecognizer: UITapGestureRecognizer!

	// MARK: - View controller lifecycle

	override func viewDidDisappear(_ animated: Bool) {
		super.viewDidAppear(animated)

		scrollView?.setZoomScale(scrollView!.minimumZoomScale, animated: true)
	}

	override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		scrollView?.updateScaleForRotation(size: self.view!.bounds.size)
	}

	func downSampleImage(completion:@escaping (_ downsampledImage:CGImage?) -> Void) {
		if let source = itemDirectURL {
			let size: CGSize = self.view.bounds.size
			let scale: CGFloat = UIScreen.main.scale
			let imageSourceOptions = [kCGImageSourceShouldCache: true] as CFDictionary

			if let imageSource = CGImageSourceCreateWithURL(source as CFURL, imageSourceOptions) {
				let maxDimensionInPixels = max(size.width, size.height) * scale
				let downsampleOptions =  [kCGImageSourceCreateThumbnailFromImageAlways: true,
										  kCGImageSourceShouldCacheImmediately: true,
										  kCGImageSourceCreateThumbnailWithTransform: true,
								   kCGImageSourceThumbnailMaxPixelSize: maxDimensionInPixels] as [CFString : Any] as CFDictionary
				serialQueue.async {

					if let downsampledImage = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, downsampleOptions) {
						OnMainThread {
							completion(downsampledImage)
						}
					} else {
						OnMainThread {
							completion(nil)
						}
					}
				}
			}
		}
	}

	// MARK: - Specific view

	override func renderItem(completion: @escaping (Bool) -> Void) {
		if itemDirectURL != nil {
			activityIndicatorView.startAnimating()

			downSampleImage {(downsampledImage) in
				self.activityIndicatorView.stopAnimating()

				if downsampledImage != nil {
					let image = UIImage(cgImage: downsampledImage!)

					if self.scrollView == nil {
						self.scrollView = ImageScrollView(frame: .zero)
						self.scrollView?.translatesAutoresizingMaskIntoConstraints = false

						self.view.addSubview(self.scrollView!)
						NSLayoutConstraint.activate([
							self.scrollView!.leftAnchor.constraint(equalTo: self.view.leftAnchor),
							self.scrollView!.rightAnchor.constraint(equalTo: self.view.rightAnchor),
							self.scrollView!.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
							self.scrollView!.topAnchor.constraint(equalTo: self.view.topAnchor)
							])

						self.scrollView?.addSubview(self.activityIndicatorView)
						NSLayoutConstraint.activate([
							self.activityIndicatorView.centerYAnchor.constraint(equalTo: self.scrollView!.centerYAnchor),
							self.activityIndicatorView.centerXAnchor.constraint(equalTo: self.scrollView!.centerXAnchor),
							self.activityIndicatorView.heightAnchor.constraint(equalToConstant: self.activityIndicatorHeight),
							self.activityIndicatorView.widthAnchor.constraint(equalTo: self.activityIndicatorView.heightAnchor)
							])

						self.scrollView?.display(image: image, inSize: self.view.bounds.size)

						self.tapToZoomGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tapToZoom))
						self.tapToZoomGestureRecognizer.numberOfTapsRequired = 2
						self.scrollView?.addGestureRecognizer(self.tapToZoomGestureRecognizer)

						self.showHideBarsTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.showHideBars))
						self.scrollView?.addGestureRecognizer(self.showHideBarsTapGestureRecognizer)

						self.tapToZoomGestureRecognizer.delegate = self
						self.showHideBarsTapGestureRecognizer.delegate = self
						self.supportsFullScreenMode = true
					} else {
						self.scrollView?.display(image: image, inSize: self.view.bounds.size)
					}

					completion(true)
				} else {
					completion(false)
				}
			}

		} else {
			let alert = ThemedAlertController(with: OCLocalizedString("Error", nil), message: OCLocalizedString("Could not get the picture", nil), okLabel: "OK")
			self.parent?.present(alert, animated: true) {
				self.parent?.dismiss(animated: true)
			}
		}
	}

	// MARK: - Frame changes
	override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
		super.viewWillTransition(to: size, with: coordinator)
		self.scrollView?.updateScaleForRotation(size: size)
	}

	// MARK: - Gesture recognizers actions.
	@objc func tapToZoom() {
		if scrollView!.zoomScale != scrollView!.minimumZoomScale {
			scrollView!.setZoomScale(scrollView!.minimumZoomScale, animated: true)
		} else {
			scrollView!.setZoomScale(scrollView!.maximumZoomScale / max_zoom_divider, animated: true)
		}

		setNeedsUpdateOfHomeIndicatorAutoHidden()
	}

	@objc func showHideBars() {
		guard let navigationController = navigationController else {
			return
		}

		if !navigationController.isNavigationBarHidden {
			navigationController.setNavigationBarHidden(true, animated: true)
		} else {
			navigationController.setNavigationBarHidden(false, animated: true)
		}
		isFullScreenModeEnabled = navigationController.isNavigationBarHidden

		setNeedsUpdateOfHomeIndicatorAutoHidden()
	}

	override var prefersHomeIndicatorAutoHidden: Bool {
		guard let navigationController = navigationController else {
			return false
		}

		guard scrollView != nil else {
			return false
		}

		guard navigationController.isNavigationBarHidden else {
			return false
		}

		return true
	}
}

// MARK: - Display Extension.
extension ImageDisplayViewController: DisplayExtension {
	private static let supportedFormatsRegex = try? NSRegularExpression(pattern: "\\A((image/(?!(gif|svg*))))", options: .caseInsensitive)

	static var customMatcher: OCExtensionCustomContextMatcher? = { (context, defaultPriority) in

		guard let regex = supportedFormatsRegex else { return .noMatch }

		if let mimeType = context.location?.identifier?.rawValue {
			let matches = regex.numberOfMatches(in: mimeType, options: .reportCompletion, range: NSRange(location: 0, length: mimeType.count))

			if matches > 0 {
				return .locationMatch
			}
		}

		return .noMatch
	}

	static var displayExtensionIdentifier: String = "org.owncloud.image"
	static var supportedMimeTypes: [String]?
	static var features: [String : Any]? = [FeatureKeys.canEdit : false]
}

// MARK: - Gesture recognizer delegete.
extension ImageDisplayViewController: UIGestureRecognizerDelegate {

	func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
		if gestureRecognizer == tapToZoomGestureRecognizer,
		   scrollView?.hasActiveImageAnalysisSelection == true, // allow selection when VisionKit image analysis is active
		   let otherGestureRecognizer = otherGestureRecognizer as? UITapGestureRecognizer,
		   otherGestureRecognizer.numberOfTapsRequired == 2 {
			return true
		}

		if gestureRecognizer === tapToZoomGestureRecognizer && otherGestureRecognizer === showHideBarsTapGestureRecognizer {
			return true
		}

		return false
	}

	func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
		if gestureRecognizer === tapToZoomGestureRecognizer && otherGestureRecognizer === showHideBarsTapGestureRecognizer {
			return false
		}

		if gestureRecognizer === showHideBarsTapGestureRecognizer && otherGestureRecognizer === tapToZoomGestureRecognizer {
			return false
		}

		return true
	}
}
