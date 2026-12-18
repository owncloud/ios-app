//
//  ActionTapGestureRecognizer.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 23.01.23.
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

open class ActionTapGestureRecognizer: UITapGestureRecognizer {
	typealias Action = (UITapGestureRecognizer) -> Void

	var action: Action

	init(action: @escaping Action) {
		self.action = action

		super.init(target: nil, action:nil) // can't pass self as target in super.init()
		self.addTarget(self, action: #selector(runAction))
	}

	@objc private func runAction(_ gestureRecognizer: UITapGestureRecognizer) {
		action(gestureRecognizer)
	}
}
