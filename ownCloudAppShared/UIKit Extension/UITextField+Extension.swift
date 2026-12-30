//
//  UITextField+Extension.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 09.08.22.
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

public extension UITextField {
	var cursorPosition : Int? {
		if let selectedTextRange = selectedTextRange, selectedTextRange.isEmpty {
			return offset(from: beginningOfDocument, to: selectedTextRange.start)
		}
		return nil
	}
}

public extension UISearchTextField {
	var cursorPositionInTextualRange : Int? {
		if let selectedTextRange = selectedTextRange, selectedTextRange.isEmpty {
			return offset(from: textualRange.start, to: selectedTextRange.start)
		}
		return nil
	}

	func textRange(from range: NSRange) -> UITextRange? {
		let textualRange = textualRange
		if let startPosition = position(from: textualRange.start, offset: range.location),
		   let endPosition = position(from: startPosition, in: .right, offset: range.length) {
		   	return textRange(from: startPosition, to: endPosition)
		}

		return nil
	}
}
