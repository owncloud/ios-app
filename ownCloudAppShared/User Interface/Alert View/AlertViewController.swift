//
//  AlertViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 26.03.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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

open class AlertViewController: UIViewController, Themeable {
	open var localizedHeader : String?
	open var localizedTitle : String
	open var localizedDescription : String

	open var options : [AlertOption]
	private var chosenOption : AlertOption?

	open var alertView : AlertView?

	open var dismissHandler : (() -> Void)?

	public init(localizedHeader: String? = nil, localizedTitle: String, localizedDescription: String, options: [AlertOption], dismissHandler: (() -> Void)? = nil) {
		self.localizedHeader = localizedHeader
		self.localizedTitle = localizedTitle
		self.localizedDescription = localizedDescription
		self.options = options

		super.init(nibName: nil, bundle: nil)

		self.dismissHandler = dismissHandler

		for option in self.options {
			let existingHandler = option.handler

			option.handler = { [weak self] (view, option) in
				existingHandler(view, option)
				self?.chosenOption = option
				self?.dismiss(animated: true, completion: nil)
			}
		}
	}

	deinit {
		Theme.shared.unregister(client: self)
	}

	override public func loadView() {
		alertView = AlertView(localizedHeader: localizedHeader, localizedTitle: localizedTitle, localizedDescription: localizedDescription, options: options)
		self.view = alertView
	}

	override public func viewDidLoad() {
		super.viewDidLoad()
		Theme.shared.register(client: self, applyImmediately: true)
	}

	override public func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		becomeFirstResponder()
	}

	override public func viewDidDisappear(_ animated: Bool) {
		super.viewDidDisappear(animated)

		if chosenOption == nil, let dismissHandler = dismissHandler {
			OnMainThread {
				dismissHandler()
			}
		}
	}

	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		self.view.apply(css: collection.css, properties: [.fill])
	}

	required public init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
}
