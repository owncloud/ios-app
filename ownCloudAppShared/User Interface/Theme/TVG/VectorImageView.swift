//
//  VectorImageView.swift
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
import PocketSVG

public class VectorImageView: UIView, Themeable {
	internal var _vectorImage : TVGImage?
	public var vectorImage : TVGImage? {
		get {
			return _vectorImage
		}

		set(newVectorImage) {
			_vectorImage = newVectorImage
			if let imageName = _vectorImage?.imageName {
				self.cssSelectors = [ .vectorImage, ThemeCSSSelector(rawValue: "\(imageName)VectorImage") ]
			} else {
				self.cssSelectors = [ .vectorImage ]
			}
			self.updateLayerWithRasteredImage()
		}
	}

	public override var bounds: CGRect {
		set(viewBounds) {
			super.bounds = viewBounds

			self.updateLayerWithRasteredImage(viewBounds: viewBounds)
		}

		get {
			return super.bounds
		}
	}

	init() {
		super.init(frame: CGRect.zero)
	}

	required public init?(coder aDecoder: NSCoder) {
		super.init(coder: aDecoder)
		Theme.shared.register(client: self)
	}

	override public init(frame: CGRect) {
		super.init(frame: frame)
		Theme.shared.register(client: self)
	}

	deinit {
		Theme.shared.unregister(client: self)
	}

	public func updateLayerWithRasteredImage(viewBounds bounds: CGRect? = nil, themeCollection: ThemeCollection = Theme.shared.activeCollection) {
		var viewBounds = bounds

		if viewBounds == nil {
			viewBounds = self.bounds
		}

		if let viewBounds, let rasterImage = _vectorImage?.image(fitInSize: viewBounds.size, themeCollection: themeCollection) {
			self.layer.contents = rasterImage.cgImage
			self.layer.contentsGravity = CALayerContentsGravity.resizeAspect
		} else {
			self.layer.contents = nil
		}
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		updateLayerWithRasteredImage(viewBounds: self.bounds, themeCollection: collection)
	}
}

extension ThemeCSSSelector {
	static let vectorImage = ThemeCSSSelector(rawValue: "vectorImage")
}
