//
//  FixedHeightImageView.swift
//  ownCloud
//
//  Created by Felix Schwarz on 23.09.19.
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

import UIKit

class FixedHeightImageView : UIImageView {
	var aspectHeight : CGFloat? {
		didSet {
			self.invalidateIntrinsicContentSize()
		}
	}

	override var intrinsicContentSize: CGSize {
		if let aspectHeight = aspectHeight, let image = image {
			let imageSize = image.size
			var intrinsicSize : CGSize = CGSize(
				width: imageSize.width * aspectHeight / imageSize.height,
				height: aspectHeight
			)

			if intrinsicSize.width < 1 { intrinsicSize.width = 1 }
			if intrinsicSize.height < 1 { intrinsicSize.height = 1 }

			return intrinsicSize
		}

		return super.intrinsicContentSize
	}
}
