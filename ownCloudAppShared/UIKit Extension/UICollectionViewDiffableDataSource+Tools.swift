//
//  UICollectionViewDiffableDataSource+Tools.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 04.04.22.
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

public extension UICollectionViewDiffableDataSource {
	func requestReconfigurationOfItems(_ items: [ItemIdentifierType], animated: Bool = true) {
		var snapshot = snapshot()
		snapshot.reconfigureItems(items)
		apply(snapshot, animatingDifferences: animated)
	}

	func requestReloadOfItems(_ items: [ItemIdentifierType], animated: Bool = true) {
		var snapshot = snapshot()
		snapshot.reloadItems(items)
		apply(snapshot, animatingDifferences: animated)
	}
}
