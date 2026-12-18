//
//  UITableView+Extension.swift
//  ownCloud
//
//  Created by Matthias Hühne on 19.03.19.
//  Copyright © 2019 ownCloud GmbH. All rights reserved.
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

extension UITableView {

	//Variable-height UITableView tableHeaderView with autolayout
	public func layoutTableHeaderView() {

		guard let headerView = self.tableHeaderView else { return }
		headerView.translatesAutoresizingMaskIntoConstraints = false

		let headerWidth = headerView.bounds.size.width
		let temporaryWidthConstraints = NSLayoutConstraint.constraints(withVisualFormat: "[headerView(width)]", options: NSLayoutConstraint.FormatOptions(rawValue: UInt(0)), metrics: ["width": headerWidth], views: ["headerView": headerView])

		headerView.addConstraints(temporaryWidthConstraints)

		headerView.setNeedsLayout()
		headerView.layoutIfNeeded()

		let headerSize = headerView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
		let height = headerSize.height
		var frame = headerView.frame

		frame.size.height = height
		headerView.frame = frame

		self.tableHeaderView = headerView

		headerView.removeConstraints(temporaryWidthConstraints)
		headerView.translatesAutoresizingMaskIntoConstraints = true
	}
}
