//
//  HelpAndSupportViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 27.06.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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
import ownCloudApp
import ownCloudAppShared

class HelpAndSupportViewController: CollectionViewController {
	init() {
		super.init(context: nil, sections: nil, useStackViewRoot: true)

		add(sections: [
			helpAndSupportSection()
		])
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewDidLoad() {
		super.viewDidLoad()

		cssSelectors = [.modal]

		navigationItem.title = OCLocalizedString("Help & Contact", nil)
		navigationItem.largeTitleDisplayMode = .always

		navigationItem.rightBarButtonItem = UIBarButtonItem(systemItem: .close, primaryAction: UIAction(handler: { [weak self] _ in
			self?.dismiss(animated: true)
		}))
	}

	func helpAndSupportSection() -> CollectionViewSection {
		var elements: [ComposedMessageElement] = []

		if let documentationURL = VendorServices.shared.documentationURL {
			elements.append(contentsOf: [
				.title(OCLocalizedString("Documentation", nil)),
				.text(OCLocalizedString("Find information, answers and solutions in the detailed documentation.", nil), style: .informal, cssSelectors: [.message]),
				.spacing(5),

				.button(OCLocalizedString("View documentation", nil), action: UIAction(handler: { [weak self] _ in
					if let self {
						VendorServices.shared.openSFWebView(on: self, for: documentationURL)
					}
				}), image: nil, cssSelectors: [ .info ]),

				.spacing(20)
			])
		}

		elements.append(contentsOf: [
			.title(OCLocalizedString("Help", nil)),
			.text(OCLocalizedString("Get in touch with our community in the forums - or file a GitHub issue to report a bug or request a feature.", nil), style: .informal, cssSelectors: [.message]),
			.spacing(5),

			.button(OCLocalizedString("File an issue", nil), action: UIAction(handler: { [weak self] _ in
				if let self {
					VendorServices.shared.openSFWebView(on: self, for: URL(string: "https://github.com/owncloud/ios-app/issues/new/choose")!)
				}
			}), image: nil, cssSelectors: [ .info ]),

			.button(OCLocalizedString("Visit the forums", nil), action: UIAction(handler: { [weak self] _ in
				if let self {
					VendorServices.shared.openSFWebView(on: self, for: URL(string: "https://central.owncloud.org/c/ios/")!)
				}
			}), image: nil, cssSelectors: [ .info ]),

			.spacing(20)
		])

		if Branding.shared.feedbackURL != nil {
			elements.append(contentsOf: [
				.title(OCLocalizedString("Feedback", nil)),

				.text(OCLocalizedString("If you have a moment to give us your feedback, please take our survey.", nil), style: .informal, cssSelectors: [.message]),
				.spacing(5),

				.button(OCLocalizedString("Take survey", nil), action: UIAction(handler: { [weak self] _ in
					if let self {
						VendorServices.shared.sendFeedback(from: self)
					}
				}), image: nil, cssSelectors: [ .info ], insets: .zero)
			])
		}

		let section = CollectionViewSection(identifier: "helpAndSupport", dataSource: OCDataSourceArray(items: [
			ComposedMessageView(elements: elements)
		]))

		return section
	}
}
