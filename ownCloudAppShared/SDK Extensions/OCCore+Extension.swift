//
//  OCCore+Extension.swift
//  ownCloud
//
//  Created by Matthias Hühne on 17.04.19.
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

import Foundation
import ownCloudSDK

extension OCCore {
	@discardableResult private func retrieveShares(for item: OCItem, scope: OCShareScope, initialPopulationHandler: @escaping (_ shares: [OCShare]) -> Void, allowPartialMatch : Bool = false, keepRunning: Bool = false) -> OCShareQuery? {
		if let shareQuery = OCShareQuery(scope: scope, item: nil) {
			shareQuery.initialPopulationHandler = { [weak self] query in
				let shares = query.queryResults.filter({ (share) -> Bool in
					return (share.itemLocation == item.location) ||
					       (allowPartialMatch && (item.location?.isLocated(in: share.itemLocation) == true))
				})
				initialPopulationHandler(shares)

				if !keepRunning {
					self?.stop(query)
				}
			}
			start(shareQuery)

			return keepRunning ? shareQuery : nil
		}

		return nil
	}

	@discardableResult public func sharesSharedWithMe(for item: OCItem, initialPopulationHandler: @escaping (_ shares: [OCShare]) -> Void, allowPartialMatch : Bool = false, keepRunning: Bool = false) -> OCShareQuery? {
		return retrieveShares(for: item, scope: .sharedWithUser, initialPopulationHandler: initialPopulationHandler, allowPartialMatch: allowPartialMatch, keepRunning: keepRunning)
	}

	@discardableResult public func acceptedCloudShares(for item: OCItem, initialPopulationHandler: @escaping (_ shares: [OCShare]) -> Void, allowPartialMatch : Bool = false, keepRunning: Bool = false) -> OCShareQuery? {
		return retrieveShares(for: item, scope: .acceptedCloudShares, initialPopulationHandler: initialPopulationHandler, allowPartialMatch: allowPartialMatch, keepRunning: keepRunning)
	}

	@discardableResult public func sharesWithReshares(for item: OCItem, initialPopulationHandler: @escaping (_ shares: [OCShare]) -> Void, changesAvailableNotificationHandler: @escaping (_ shares: [OCShare]) -> Void, keepRunning: Bool) -> OCShareQuery? {
		if let shareQuery = OCShareQuery(scope: .itemWithReshares, item: item) {
			shareQuery.initialPopulationHandler = { [weak self] query in
				initialPopulationHandler(query.queryResults)

				if !keepRunning {
					self?.stop(query)
				}
			}
			shareQuery.changesAvailableNotificationHandler = { query in
				changesAvailableNotificationHandler(query.queryResults)
			}
			start(shareQuery)

			return keepRunning ? shareQuery : nil
		}

		return nil
	}

	public func retrieveParentItems(for item: OCItem) -> [OCItem] {
		var parentItems : [OCItem] = []

		if item.parentLocalID != nil {
			if let parentItem = item.parentItem(from: self) {
				if item.parentLocalID != nil {
					parentItems.append(parentItem)
					let items = self.retrieveParentItems(for: parentItem)
					parentItems.append(contentsOf: items.reversed())
				}
			}
		}

		return parentItems.reversed()
	}

	public func updateLastUsed(for inItem: OCItem) {
		schedule(inCoreQueue: { [weak self] in
			if let self, let location = inItem.location, let item = try? self.cachedItem(at: location) {
				item.lastUsed = .now
				item.updateSeed()

				self.performUpdates(forAddedItems: nil, removedItems: nil, updatedItems: [item], refreshLocations: nil, newSyncAnchor: nil, beforeQueryUpdates: nil, afterQueryUpdates: nil, queryPostProcessor: nil, skipDatabase: false)
			}
		})
	}
}
