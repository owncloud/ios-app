//
//  ItemLayout.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 04.04.23.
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

public enum ItemLayout: CaseIterable {
	// MARK: - Layouts
	case list
	case grid
	case gridLowDetail
	case gridNoDetail

	public func labelAndIcon() -> (String, UIImage?) {
		switch self {
			case .list:
				return (OCLocalizedString("List", nil), OCSymbol.icon(forSymbolName: "list.bullet"))

			case .grid:
				return (OCLocalizedString("Grid", nil), OCSymbol.icon(forSymbolName: "square.grid.2x2"))

			case .gridLowDetail:
				return (OCLocalizedString("Item grid", nil), OCSymbol.icon(forSymbolName: "text.below.photo"))

			case .gridNoDetail:
				return (OCLocalizedString("Image grid", nil), OCSymbol.icon(forSymbolName: "photo"))
		}
	}

	// MARK: - Layout information
	public func sectionCellLayout(for traitCollection: UITraitCollection, collectionView: UICollectionView? = nil) -> CollectionViewSection.CellLayout {
		switch self {
			case .list:
				return .list(appearance: .plain, contentInsets: NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))

			case .grid, .gridLowDetail, .gridNoDetail:
				let titleAndDetailsHeight = UniversalItemListCell.titleAndDetailsHeight(withTitle: (self != .gridNoDetail), withPrimarySegment: (self == .grid), withSecondarySegment: (self == .grid))

				return .fillingGrid(minimumWidth: 130, maximumWidth: 160, computeHeight: { width in
					return (width * 3 / 4) + titleAndDetailsHeight
				}, cellSpacing: NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5), sectionInsets: NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5), center: true)
		}
	}

	public var cellStyleType: CollectionViewCellStyle.StyleType {
		switch self {
			case .list:
				return .tableCell

			case .grid:
				return .gridCell

			case .gridLowDetail:
				return .gridCellLowDetail

			case .gridNoDetail:
				return .gridCellNoDetail
		}
	}

	public var cellStyle: CollectionViewCellStyle {
		return CollectionViewCellStyle(with: cellStyleType)
	}
}
