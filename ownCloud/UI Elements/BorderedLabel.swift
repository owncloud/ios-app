//
//  BorderedLabel.swift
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

class BorderedLabel: UIView {

	// MARK: - Constants
	private let cornerRadius : CGFloat = 5.0
	private let borderWidth : CGFloat = 1.0
	private let horizontalPadding : CGFloat = 10.0
	private let verticalPadding : CGFloat = 20.0
	private let verticalLabelPadding : CGFloat = 5.0

	// MARK: - Instance Variables
	private var label = UILabel()
	private var font : UIFont = UIFont.systemFont(ofSize: 14)
	public var labelText : String = "" {
		didSet {
			label.text = labelText
		}
	}
	public var mainColor : UIColor = UIColor.black {
		didSet {
			self.layer.borderColor = mainColor.cgColor
			label.textColor = mainColor
		}
	}

	// MARK: - Init & Deinit

	init() {
		super.init(frame: CGRect.zero)
		styleView()
	}

	init(text: String, color: UIColor) {
		super.init(frame: CGRect.zero)
		labelText = text
		mainColor = color
		styleView()
	}

	required init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	// MARK: - Prepare and Update View

	private func styleView() {
		self.layer.cornerRadius = cornerRadius
		self.layer.borderWidth = borderWidth
		self.layer.borderColor = mainColor.cgColor

		label.textAlignment = .center
		label.font = font
		label.numberOfLines = 1
		label.text = labelText
		label.translatesAutoresizingMaskIntoConstraints = false
		label.textColor = mainColor
		self.addSubview(label)

		NSLayoutConstraint.activate([
			label.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: horizontalPadding),
			label.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -horizontalPadding),
			label.topAnchor.constraint(equalTo: self.topAnchor),
			label.bottomAnchor.constraint(equalTo: self.bottomAnchor),
			label.widthAnchor.constraint(greaterThanOrEqualToConstant: 0),
			label.heightAnchor.constraint(greaterThanOrEqualToConstant: 0)
			])
	}

	public func update(text: String, color: UIColor) {
		labelText = text
		mainColor = color
	}

}
