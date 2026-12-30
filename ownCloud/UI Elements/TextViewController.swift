//
//  TextViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 23.08.18.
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
import ownCloudAppShared

class TextViewController: UIViewController, Themeable {
	var textView : UITextView?

	var attributedText : NSAttributedString? {
		didSet {
			textView?.attributedText = attributedText
		}
	}
	var plainText : String? {
		didSet {
			textView?.text = plainText
		}
	}

	deinit {
		Theme.shared.unregister(client: self)
	}

	override func loadView() {
		textView = UITextView()

		textView?.isEditable = false
		textView?.allowsEditingTextAttributes = false

		self.view = textView

		if attributedText != nil {
			textView?.attributedText = attributedText
		} else {
			textView?.text = plainText
		}

		Theme.shared.register(client: self, applyImmediately: true)
	}

	func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		textView?.apply(css: collection.css, properties: [.stroke, .fill])
	}
}
