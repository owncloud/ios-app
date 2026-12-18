//
//  UIImage+Extension.swift
//  ownCloud
//
//  Created by Felix Schwarz on 11.04.18.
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

public extension UIImage {
	static func imageWithSize(size: CGSize, scale: CGFloat, _  renderBlock: ((_ contentRect: CGRect) -> Void)?) -> UIImage? {
		var image : UIImage?

		UIGraphicsBeginImageContextWithOptions(size, false, scale)

		if renderBlock != nil {
			renderBlock?(CGRect(x: 0, y: 0, width: size.width, height: size.height))
		}

		image = UIGraphicsGetImageFromCurrentImageContext()

		UIGraphicsEndImageContext()

		return image
	}

	func tinted(with color: UIColor, operation: CGBlendMode = CGBlendMode.sourceAtop) -> UIImage? {
		return UIImage.imageWithSize(size: self.size, scale: self.scale, { (contentRect) in
			self.draw(at: CGPoint.zero, blendMode: .normal, alpha: 1.0)

			color.setFill()

			UIRectFillUsingBlendMode(contentRect, operation)
		})
	}

	func paddedTo(width: CGFloat? = nil, height : CGFloat? = nil) -> UIImage? {
		let origSize = size
		let newSize : CGSize = CGSize(width: width ?? origSize.width, height: height ?? origSize.height)
		var image : UIImage? = UIImage.imageWithSize(size: newSize, scale: scale, { (contentRect) in
			self.draw(at: CGPoint(x: Int((contentRect.size.width - origSize.width) / 2), y: Int((contentRect.size.height - origSize.height) / 2)))
		})

		if image != nil, image?.renderingMode != self.renderingMode {
			image = image?.withRenderingMode(self.renderingMode)
		}

		return image
	}

	func withInset(_ insets: UIEdgeInsets) -> UIImage? {
		let cgSize = CGSize(width: self.size.width + insets.left * self.scale + insets.right * self.scale,
				    height: self.size.height + insets.top * self.scale + insets.bottom * self.scale)

		UIGraphicsBeginImageContextWithOptions(cgSize, false, self.scale)
		defer { UIGraphicsEndImageContext() }

		let origin = CGPoint(x: insets.left * self.scale, y: insets.top * self.scale)
		self.draw(at: origin)

		return UIGraphicsGetImageFromCurrentImageContext()?.withRenderingMode(self.renderingMode)
	}
}
