//
//  DiagnosticViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 27.07.20.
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
import ownCloudSDK
import ownCloudAppShared

protocol DiagnosticNodeGenerator : OCActivity {
	var isDiagnosticNodeGenerationAvailable : Bool { get }
	func provideDiagnosticNode(for context: OCDiagnosticContext, completion: @escaping (_ groupNode: OCDiagnosticNode?, _ style: DiagnosticViewController.Style) -> Void)
}

class DiagnosticViewController: StaticTableViewController {

	var context : OCDiagnosticContext?
	var clientContext: ClientContext?

	var rootNode : OCDiagnosticNode?
	var nodes : [OCDiagnosticNode]? {
		didSet {
			rebuildTable()
		}
	}

	enum Style {
		case flat
		case hierarchical
	}

	init(for node: OCDiagnosticNode, context: OCDiagnosticContext?, clientContext: ClientContext? = nil, style: Style = .hierarchical) {
		self.context = context
		self.clientContext = clientContext
		self.style = style

		super.init(style: .grouped)

		self.rootNode = node

		self.navigationItem.title = node.label

		self.navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "square.and.arrow.up"), style: .plain, target: self, action: #selector(self.shareAsMarkdown(_:)))
		self.navigationItem.rightBarButtonItem?.accessibilityLabel = OCLocalizedString("Share Diagnostics", nil)
		self.nodes = node.children

		rebuildTable()
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	open override func viewDidLoad() {
		super.viewDidLoad()

		self.tableView.contentInset.bottom = self.tabBarController?.tabBar.frame.height ?? 0
	}

	private var style : Style
	private var section : StaticTableViewSection?
	private var newSections : [StaticTableViewSection]?

	private func add(nodes: [OCDiagnosticNode]) {
		for node in nodes {
			if node.isEmpty { continue }

			switch node.type {
				case .info:
					let length = (node.content?.count ?? 0) + (node.label?.count ?? 0)

					if length < 40 {
						section?.add(row: StaticTableViewRow(valueRowWithAction: nil, title: node.label ?? "", value: node.content ?? ""))
					} else {
						section?.add(row: StaticTableViewRow(rowWithAction: nil, title: node.label ?? "", subtitle: node.content))
					}

				case .action:
					section?.add(row: StaticTableViewRow(buttonWithAction: { [weak self] (_, _) in
						node.action?(self?.context)

						if let self = self {
							_ = NotificationHUDViewController(on: self, title: node.label ?? "", subtitle: OCLocalizedString("Action executed", nil), completion: {
							})
						}
					}, title: node.label ?? "", style: .plain))

				case .group:
					switch style {
						case .flat:
							if let children = node.children {
								section = StaticTableViewSection(headerTitle: node.label)
								newSections?.append(section!)

								add(nodes: children)
							}

						case .hierarchical:
							section?.add(row: StaticTableViewRow(rowWithAction: { [weak self, weak context] (_, _) in
								let viewController = DiagnosticViewController(for: node, context: context, clientContext: self?.clientContext, style: self?.style ?? .hierarchical)

								if let clientContext = self?.clientContext {
									clientContext.pushViewControllerToNavigation(context: clientContext, provider: { context in
										return viewController
									}, push: true, animated: true)
								} else {
									self?.navigationController?.pushViewController(viewController, animated: true)
								}
							}, title: node.label ?? "", accessoryType: .disclosureIndicator))
					}
			}
		}
	}

	func rebuildTable() {
		newSections = []

		if let nodes = nodes {
			section = StaticTableViewSection(headerTitle: nil)
			newSections?.append(section!)

			add(nodes: nodes)
		}

		self.sections = newSections ?? []
	}

	@objc func shareAsMarkdown(_ sender: UIBarButtonItem) {
		if let markdown = self.rootNode?.composeMarkdown() {
			let shareViewController = UIActivityViewController(activityItems: [markdown], applicationActivities:nil)

			if UIDevice.current.isIpad {
				shareViewController.popoverPresentationController?.barButtonItem = sender
			}

			self.present(shareViewController, animated: true, completion: nil)
		}
	}
}
