//
//  VectorImage.swift
//  ownCloud
//
//  Created by Felix Schwarz on 12.04.18.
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

class VectorImage: NSObject {
	var image : TVGImage
	private var rasteredImages : [String:UIImage] = [:]
	private var lastSeenIdentifier : String?

	init(with tvgImage: TVGImage) {
		self.image = tvgImage
	}

	func rasteredImage(fitInSize: CGSize, themeCollection: ThemeCollection? = nil, cacheIfPossible: Bool = true) -> UIImage? {
		var uiImage : UIImage?
		let sizeString = NSCoder.string(for: fitInSize)
		let identifier = themeCollection?.identifier

		if identifier != nil, cacheIfPossible {
			OCSynchronized(self) {
				if identifier != lastSeenIdentifier {
					flushRasteredImages()
					lastSeenIdentifier = identifier
				}

				uiImage = rasteredImages[sizeString]

				if uiImage == nil {
					uiImage = image.image(fitInSize: fitInSize, themeCollection: themeCollection)

					if uiImage == nil {
						rasteredImages[sizeString] = uiImage
					}
				}
			}
		} else {
			uiImage = image.image(fitInSize: fitInSize, themeCollection: themeCollection)
		}

		return uiImage
	}

	func flushRasteredImages() {
		OCSynchronized(self) {
			rasteredImages.removeAll()
		}
	}
}
