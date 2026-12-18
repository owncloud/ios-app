//
//  ShortcutFileDisplayViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 08.04.24.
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
import ownCloudAppShared

class ShortcutFileDisplayViewController: DisplayViewController {
	override func renderItem(completion: @escaping (Bool) -> Void) {
		if let itemDirectURL, let core = clientContext?.core {
			INIFile.resolveShortcutFile(at: itemDirectURL, core: core, result: { [weak self] error, url, item in
				OnMainThread {
					if let error {
						let alertController = ThemedAlertController(with: OCLocalizedString("Error", nil), message: error.localizedDescription, okLabel: OCLocalizedString("OK", nil), action: nil)
						self?.present(alertController, animated: true)
					} else if item != nil {
						self?.presentShortcutWith(item: item)
					} else {
						self?.presentShortcutWith(url: url)
					}
				}
			})
		}

		completion(true)
	}

	func presentShortcutWith(url: URL? = nil, item: OCItem? = nil) {
		let rootView = ThemeCSSView(withSelectors: [])
		rootView.translatesAutoresizingMaskIntoConstraints = false

		let openButton = ThemeCSSButton(withSelectors: [])
		openButton.translatesAutoresizingMaskIntoConstraints = false
		rootView.addSubview(openButton)

		var openButtonConfig = UIButton.Configuration.bordered()

		if let url {
			let urlTitleLabel = ThemeCSSLabel(withSelectors: [])
			urlTitleLabel.translatesAutoresizingMaskIntoConstraints = false

			let urlLabel = ThemeCSSLabel(withSelectors: [ .secondary ])
			urlLabel.translatesAutoresizingMaskIntoConstraints = false

			rootView.addSubview(urlTitleLabel)
			rootView.addSubview(urlLabel)

			urlTitleLabel.textAlignment = .center
			urlTitleLabel.font = UIFont.preferredFont(forTextStyle: .headline, with: .bold)
			urlTitleLabel.text = OCLocalizedString("Shortcut", nil)

			urlLabel.textAlignment = .center
			urlLabel.font = UIFont.preferredFont(forTextStyle: .subheadline, with: .regular)
			urlLabel.text = url.absoluteString

			NSLayoutConstraint.activate([
				urlTitleLabel.leadingAnchor.constraint(equalTo: rootView.leadingAnchor, constant: 10),
				urlTitleLabel.trailingAnchor.constraint(equalTo: rootView.trailingAnchor, constant: -10),
				urlTitleLabel.bottomAnchor.constraint(equalTo: urlLabel.topAnchor, constant: -10),

				urlLabel.leadingAnchor.constraint(equalTo: rootView.leadingAnchor, constant: 10),
				urlLabel.trailingAnchor.constraint(equalTo: rootView.trailingAnchor, constant: -10),
				urlLabel.bottomAnchor.constraint(equalTo: rootView.centerYAnchor, constant: -10),

				openButton.topAnchor.constraint(equalTo: rootView.centerYAnchor, constant: 20),
				openButton.centerXAnchor.constraint(equalTo: rootView.centerXAnchor)
			])

			openButtonConfig.title = OCLocalizedString("Open link", nil)
		}

		if let item, let core = clientContext?.core {
			let itemView = MoreViewHeader(for: item, with: core)

			rootView.addSubview(itemView)

			NSLayoutConstraint.activate([
				itemView.leadingAnchor.constraint(greaterThanOrEqualTo: rootView.leadingAnchor, constant: 10),
				itemView.trailingAnchor.constraint(lessThanOrEqualTo: rootView.trailingAnchor, constant: -10),
				itemView.centerXAnchor.constraint(equalTo: rootView.centerXAnchor),
				itemView.bottomAnchor.constraint(equalTo: rootView.centerYAnchor, constant: 0),

				openButton.topAnchor.constraint(equalTo: rootView.centerYAnchor, constant: 20),
				openButton.centerXAnchor.constraint(equalTo: rootView.centerXAnchor)
			])

			openButtonConfig.title = OCLocalizedString("Open shortcut", nil)
		}

		openButtonConfig.cornerStyle = .large

		openButton.translatesAutoresizingMaskIntoConstraints = false
		openButton.configuration = openButtonConfig
		openButton.addAction(UIAction(handler: { [weak self] _ in
			self?.open(url: url, item: item)
		}), for: .primaryActionTriggered)

		view.addSubview(rootView)
		view.embed(toFillWith: rootView, insets: .zero, enclosingAnchors: view.safeAreaAnchorSet)
	}

	func open(url: URL? = nil, item: OCItem? = nil) {
		if let url {
			UIApplication.shared.open(url) { success in
				if !success {
					OnMainThread {
						let alert = ThemedAlertController(title: OCLocalizedString("Opening link failed", nil), message: nil, preferredStyle: .alert)
						alert.addAction(UIAlertAction(title: OCLocalizedString("OK", nil), style: .default))
						self.present(alert, animated: true)
					}
				}
			}
		}

		if let item {
			_ = item.openItem(from: nil, with: clientContext, animated: true, pushViewController: true, completion: nil)
		}
	}
}

extension ShortcutFileDisplayViewController: DisplayExtension {
	static var displayExtensionIdentifier: String = "org.owncloud.url-shortcut"
	static var supportedMimeTypes: [String]? = ["text/uri-list"]
	static var features: [String : Any]? = [FeatureKeys.canEdit : false]

	static var customMatcher: OCExtensionCustomContextMatcher? = { (context, defaultPriority) in
		if OpenShortcutFileAction.openShortcutMode == .none {
			return .noMatch
		}

		return defaultPriority
	}
}
