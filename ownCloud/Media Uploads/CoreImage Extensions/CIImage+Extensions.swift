//
//  CIImage+Extensions.swift
//  ownCloud
//
//  Created by Michael Neuwert on 17.07.2019.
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

import CoreImage

extension CIImage {

	enum ImageExportError : Error {
		case missingRepresentation
	}

	enum OutputImageFormat { case HEIF, JPEG}

	func convert(targetURL:URL, outputFormat:OutputImageFormat) -> Error? {

		// Conversion to JPEG required
		let colorSpace = CGColorSpaceCreateDeviceRGB()
		let ciContext = CIContext()
		var imageData : Data?
		var outError: Error?

		func cleanUpCoreImageRessources() {
			// Release memory consuming resources
			imageData = nil
			ciContext.clearCaches()
		}

		defer {
			cleanUpCoreImageRessources()
		}

		switch outputFormat {
		case .JPEG:
			imageData = ciContext.jpegRepresentation(of: self, colorSpace: colorSpace)
		case .HEIF:
			imageData = ciContext.heifRepresentation(of: self, format: CIFormat.RGBA8, colorSpace: colorSpace)
		}

		if imageData != nil {
			do {
				try imageData!.write(to: targetURL)
			} catch let error as NSError {
				outError = error
			}
		} else {
			outError = ImageExportError.missingRepresentation
		}

		return outError

	}
}
