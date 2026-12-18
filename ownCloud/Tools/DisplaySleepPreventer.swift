//
//  DisplaySleepPreventer.swift
//  ownCloud
//
//  Created by Felix Schwarz on 25.03.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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

class DisplaySleepPreventer : NSObject {
	static var shared : DisplaySleepPreventer = DisplaySleepPreventer()

	typealias Reason = String

	private var preventCount : Int = 0
	private var preventReasons : Set<Reason> = Set()

	private var effectiveReasonCount : Int {
		return preventCount + preventReasons.count
	}

	func isPreventing(for reason: Reason) -> Bool {
		return preventReasons.contains(reason)
	}

	func startPreventingDisplaySleep(for reason: Reason? = nil) {
		if effectiveReasonCount == 0 {
			UIApplication.shared.isIdleTimerDisabled = true
		}

		if let reason = reason {
			preventReasons.insert(reason)
		} else {
			preventCount += 1
		}
	}

	func stopPreventingDisplaySleep(for reason: Reason? = nil) {
		if effectiveReasonCount > 0 {
			if let reason = reason {
				preventReasons.remove(reason)
			} else {
				preventCount -= 1
			}

			if effectiveReasonCount == 0 {
				UIApplication.shared.isIdleTimerDisabled = false
			}
		}
	}
}
