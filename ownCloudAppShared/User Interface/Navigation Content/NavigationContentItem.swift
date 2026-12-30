//
//  NavigationContentItem.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 24.01.23.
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

public class NavigationContentItem: NSObject {
	public var identifier: String

	public var area: NavigationContent.Area
	public var priority: NavigationContent.Priority
	public var visibleInPriorities: [NavigationContent.Priority]
	public var position: NavigationContent.Position

	public var items: [UIBarButtonItem]? {
		didSet {

		}
	}

	public var titleView: UIView?
	public var title: String?

	public init(identifier: String, area: NavigationContent.Area, priority: NavigationContent.Priority, position: NavigationContent.Position, items: [UIBarButtonItem]? = nil, titleView: UIView? = nil, title: String? = nil) {
		self.identifier = identifier
		self.area = area
		self.priority = priority
		self.visibleInPriorities = [ priority ]
		self.position = position

		super.init()

		self.titleView = titleView
		self.title = title
		self.items = items
	}
}
