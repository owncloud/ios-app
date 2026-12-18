//
//  NSMutableAttributedString+AppendStyled.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 20.04.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

public extension NSMutableAttributedString {
	var boldFont: UIFont { return UIFont.preferredFont(forTextStyle: .headline) }
	var normalFont: UIFont { return UIFont.preferredFont(forTextStyle: .subheadline) }
	var smallBoldFont: UIFont { return UIFont.preferredFont(forTextStyle: .subheadline, with: .semibold) }
	var smallNormalFont: UIFont { return UIFont.preferredFont(forTextStyle: .subheadline) }

	func appendBold(_ value:String, small: Bool = false) -> NSMutableAttributedString {
		let attributes:[NSAttributedString.Key : Any] = [
			.font : small ? smallBoldFont : boldFont
		]

		self.append(NSAttributedString(string: value, attributes:attributes))
		return self
	}

	func appendNormal(_ value:String, small: Bool = false) -> NSMutableAttributedString {
		let attributes:[NSAttributedString.Key : Any] = [
			.font : small ? smallNormalFont : normalFont
		]

		self.append(NSAttributedString(string: value, attributes:attributes))
		return self
	}
}
