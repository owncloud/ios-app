//
//  Calendar+Extension.swift
//  ownCloudAppShared
//
//  Created by Matthias Hühne on 27.09.19.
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

public extension Calendar {
	func dateTimeComponents(from date: Date) -> DateComponents {
		let components : Set<Calendar.Component> = [.day, .month, .year, .hour, .minute, .second]
		return self.dateComponents(components, from: date)
	}
}
