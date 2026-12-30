//
//  CustomQuerySearchTokenizer.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 25.08.22.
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
import ownCloudApp

open class CustomQuerySearchTokenizer : SearchTokenizer {
	open override func shouldTokenize(segment: OCSearchSegment) -> SearchToken? {
		// Determine if that parsing this segment would result in a non-itemname query condition
		if let queryCondition = OCQueryCondition.fromSearchTerm(segment.segmentedString) {
			if let property = queryCondition.property {
				if (property != .name) || (queryCondition.operator != .propertyContains) {
					// Non-itemname, property-based query condition -> generate search token
					return queryCondition.generateSearchToken(fallbackText: segment.segmentedString, inputComplete: !segment.hasCursor)
				}
			} else {
				// Non-itemname, logic-based query condition -> generate search token
				return queryCondition.generateSearchToken(fallbackText: segment.segmentedString, inputComplete: !segment.hasCursor)
			}
		}

		// Do not generate a search token
		return nil
	}

	open override func composeTextElement(segment: OCSearchSegment) -> SearchElement {
		// Compose search element with query condition representation
		return SearchElement(text: segment.segmentedString, representedObject: OCQueryCondition.fromSearchTerm(segment.segmentedString), inputComplete: !segment.hasCursor)
	}
}
