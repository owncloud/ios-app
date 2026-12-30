//
//  DataSourceCondition.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 22.02.23.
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
import ownCloudSDK

open class DataSourceCondition: NSObject {
	public enum Condition {
		// Item count
		case empty
		case countEqual(_ itemCount: Int)
		case countMinimum(_ itemCount: Int)
		case countMaximum(_ itemCount: Int)

		// Logic combination of conditions
		case allOf(_ conditions: [DataSourceCondition])
		case anyOf(_ conditions: [DataSourceCondition])
	}

	public typealias Action = (_ condition: DataSourceCondition) -> Void
	open weak var parent: DataSourceCondition?

	open var datasource: OCDataSource?
	var subscription: OCDataSourceSubscription?
	open var condition: Condition {
		willSet {
			setParentOf(condition: condition, to: nil)
		}

		didSet {
			setParentOf(condition: condition, to: self)
		}
	}

	private func setParentOf(condition: Condition, to newParent: DataSourceCondition?) {
		switch condition {
			case .anyOf(let conditions):
				for condition in conditions {
					condition.parent = newParent
				}

			case .allOf(let conditions):
				for condition in conditions {
					condition.parent = newParent
				}

			default: break
		}
	}

	var action: Action?

	open var fulfilled: Bool? {
		didSet {
			if fulfilled != oldValue {
				if let parent {
					parent.updateResult(fromChild: self)
				}

				if let action {
					action(self)
				}
			}
		}
	}

	public init(_ inCondition: Condition, with inDatasource: OCDataSource? = nil, initial: Bool = false, action inAction: Action? = nil) {
		condition = inCondition

		super.init()

		datasource = inDatasource
		subscription = datasource?.subscribe(updateHandler: { [weak self] subscription in
			self?.updateResult(fromSubscription: subscription)
		}, on: .main, trackDifferences: false, performInitialUpdate: true)

		updateResult()

		setParentOf(condition: condition, to: self)
		action = inAction

		if initial, let action,
		   fulfilled != nil { // only make initial call if a fulfilled state could already be computed - for condition types where this is not possible right away the subscription's `performInitialUpdate: true` parameter will make sure the initial call is performed as soon as fulfilled could be determined
			action(self)
		}
	}

	deinit {
		subscription?.terminate()
	}

	func updateResult(fromSubscription subscription: OCDataSourceSubscription? = nil, fromChild childCondition: DataSourceCondition? = nil) {
		if let subscription {
			let snapshot = subscription.snapshotResettingChangeTracking(true)

			switch condition {
				case .empty:
					fulfilled = snapshot.numberOfItems == 0

				case .countEqual(let numberOfItems):
					fulfilled = snapshot.numberOfItems == numberOfItems

				case .countMinimum(let numberOfItems):
					fulfilled = snapshot.numberOfItems >= numberOfItems

				case .countMaximum(let numberOfItems):
					fulfilled = snapshot.numberOfItems <= numberOfItems

				default: break
			}
		}

		switch condition {
			case .allOf(let conditions):
				var newFulfilled: Bool = true

				for childCondition in conditions {
					if childCondition.fulfilled != true {
						newFulfilled = false
						break
					}
				}

				fulfilled = newFulfilled

			case .anyOf(let conditions):
				var newFulfilled: Bool = false

				for childCondition in conditions {
					if childCondition.fulfilled == true {
						newFulfilled = true
						break
					}
				}

				fulfilled = newFulfilled

			default: break
		}
	}
}
