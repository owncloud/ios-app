//
//  OCResourceText+ViewProvider.swift
//  ownCloud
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
import ownCloudSDK
import Down

class ThemeableTextView : UITextView, Themeable {
	init() {
		super.init(frame: .zero, textContainer: nil)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	private var _themeRegistered = false
	public override func didMoveToWindow() {
		super.didMoveToWindow()

		if window != nil, !_themeRegistered {
			_themeRegistered = true
			Theme.shared.register(client: self)
		}
	}

	func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		backgroundColor = collection.css.getColor(.fill, for: self)
		textColor = collection.css.getColor(.stroke, for: self)
	}
}

extension OCResourceText : ownCloudSDK.OCViewProvider {
	public func provideView(for size: CGSize, in context: OCViewProviderContext?, completion completionHandler: @escaping (UIView?) -> Void) {
		var attributedText : NSAttributedString?

		if let mimeType {
			switch mimeType {
				case "text/markdown":
					// Render mark down
					if let text = text?.trimmingCharacters(in: .whitespacesAndNewlines) {
						let down = Down(markdownString: text)
						let styler = DownStyler()

						if let attributedString = try? down.toAttributedString(.default, styler: styler) {
							attributedText = attributedString
						}
					}

				default: break
			}
		}

		let textView = ThemeableTextView()

		textView.translatesAutoresizingMaskIntoConstraints = false

		textView.isEditable = false
		textView.isScrollEnabled = false

		if let attributedText {
			textView.attributedText = attributedText
		} else if let text {
			textView.text = text
			textView.font = UIFont.preferredFont(forTextStyle: .body)
		}

		textView.setContentCompressionResistancePriority(.required, for: .vertical)

		completionHandler(textView)
	}
}
