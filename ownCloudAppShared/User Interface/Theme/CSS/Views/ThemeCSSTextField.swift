//
//  ThemeCSSTextField.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 27.03.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

public extension UITextInput {
	func range(from textRange: UITextRange) -> NSRange {
		let startOffset = offset(from: beginningOfDocument, to: textRange.start)
		let endOffset = offset(from: beginningOfDocument, to: textRange.end)

		return NSRange(location: startOffset, length: endOffset-startOffset+1)
	}
}

public class ThemeCSSTextField: UITextField, Themeable {
	private var hasRegistered : Bool = false

	open var requiredFileExtension: String?

	override open func didMoveToWindow() {
		super.didMoveToWindow()

		if window != nil, !hasRegistered {
			hasRegistered = true
			Theme.shared.register(client: self, applyImmediately: true)
		}
	}

	override open var isEnabled: Bool {
		didSet {
			if hasRegistered {
				applyThemeCollection(theme: Theme.shared, collection: Theme.shared.activeCollection, event: .update)
			}
		}
	}

	open func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		self.applyThemeCollection(collection)
	}

	public override func shouldChangeText(in range: UITextRange, replacementText: String) -> Bool {
		if let requiredFileExtension, let previousText = text,
		   let textRange = Range(self.range(from: range), in: previousText) {
			let newName = previousText.replacingCharacters(in: textRange, with: replacementText)
			return (newName as NSString).pathExtension == requiredFileExtension || (newName == ".\(requiredFileExtension)")
		}

		return super.shouldChangeText(in: range, replacementText: replacementText)
	}

	public override var selectedTextRange: UITextRange? {
		didSet {
			if let requiredFileExtension {
				if let selectedTextRange,
				   let maxAllowedPosition = position(from: endOfDocument, offset: -requiredFileExtension.count-1),
				   compare(selectedTextRange.end, to: maxAllowedPosition) == .orderedDescending {
					self.selectedTextRange = textRange(from: selectedTextRange.start, to: maxAllowedPosition)
				}
			}
		}
	}
}
