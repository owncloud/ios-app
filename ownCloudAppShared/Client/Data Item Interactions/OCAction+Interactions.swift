//
//  OCAction+Interactions.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 30.05.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

extension OCAction : DataItemSelectionInteraction {
	public func handleSelection(in viewController: UIViewController?, with context: ClientContext?, completion: ((Bool, Bool) -> Void)?) -> Bool {
		guard (self as? CollectionSidebarAction) == nil else {
			// Use openItem() for CollectionSidebarAction
			return false
		}

		var options: [OCActionRunOptionKey:Any] = [:]

		if let context {
			options[.clientContext] = context
		}

		let automaticDeselection = self.automaticDeselection

		run(options: options, completionHandler: { error in
			completion?(error == nil, automaticDeselection)
		})

		return true
	}

	public func allowSelection(in viewController: UIViewController?, section: CollectionViewSection?, with context: ClientContext?) -> Bool {
		return selectable
	}
}

extension OCAction : DataItemDropInteraction {
	public func allowDropOperation(for session: UIDropSession, with context: ClientContext?) -> UICollectionViewDropProposal? {
		if supportsDrop == false {
			return nil
		}

		if session.localDragSession == nil {
			return nil
		}

		return UICollectionViewDropProposal(operation: .move, intent: .insertIntoDestinationIndexPath)
	}

	public func performDropOperation(of items: [UIDragItem], with context: ClientContext?, handlingCompletion: @escaping (Bool) -> Void) {
		var options: [OCActionRunOptionKey:Any] = [:]

		if let context {
			options[.clientContext] = context
		}

		run(options: options, completionHandler: { error in
			handlingCompletion(error == nil)
		})
	}
}
