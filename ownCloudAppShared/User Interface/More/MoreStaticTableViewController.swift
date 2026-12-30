//
//  MoreStaticTableViewController.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 17/08/2018.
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

open class MoreStaticTableViewController: StaticTableViewController {

	private var themeApplierTokens: [ThemeApplierToken]

	override public init(style: UITableView.Style) {
		themeApplierTokens = []
		super.init(style: style)

		cssSelectors = [.more]
	}

	deinit {
		themeApplierTokens.forEach({ token in Theme.shared.remove(applierForToken: token) })
	}

	required public init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	open override func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		if let title = (sections[section] as? MoreStaticTableViewSection)?.headerAttributedTitle {
			let containerView = ThemeCSSView(withSelectors: [.sectionHeader])
			let label = ThemeCSSLabel(withSelectors: [.label])
			label.translatesAutoresizingMaskIntoConstraints = false
			containerView.addSubview(label)
			NSLayoutConstraint.activate([
				label.leftAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.leftAnchor, constant: 20),
				label.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
				label.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10),
				label.rightAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.rightAnchor, constant: -20)
			])

			label.attributedText = title

			let messageApplierToken = Theme.shared.add(applier: { (_, collection, _) in
				label.applyThemeCollection(collection)
			})

			themeApplierTokens.append(messageApplierToken)

			return containerView
		}

		return nil
	}

	open override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		if  (sections[section] as? MoreStaticTableViewSection)?.headerAttributedTitle != nil {
			return UITableView.automaticDimension
		}
		return UITableView.automaticDimension
	}

	open override func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
		return CGFloat.leastNormalMagnitude
	}

	open override func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
		return nil
	}
}

open class MoreStaticTableViewSection : StaticTableViewSection {
	public var headerAttributedTitle : NSAttributedString?
	public var footerAttributedTitle : NSAttributedString?

	convenience public init(headerAttributedTitle theHeaderTitle: NSAttributedString? = nil, footerAttributedTitle theFooterTitle: NSAttributedString? = nil, identifier : String? = nil, rows rowsToAdd: [StaticTableViewRow] = Array()) {
		self.init()

		self.headerAttributedTitle = theHeaderTitle
		self.footerAttributedTitle = theFooterTitle

		self.identifier  = identifier

		self.add(rows: rowsToAdd)
	}
}
