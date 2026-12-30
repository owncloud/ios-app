//
//  DispatchQueueTools.swift
//  ownCloud
//
//  Created by Felix Schwarz on 05.05.18.
//  Copyright © 2018 ownCloud GmbH. All rights reserved.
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

public func OnMainThread(async: Bool = true, after: TimeInterval? = nil, inline: Bool = false, _ block: @escaping () -> Void) {
	if inline {
		if Thread.isMainThread {
			block()
			return
		}
	}

	if let after = after {
		DispatchQueue.main.asyncAfter(deadline: .now() + after, execute: block)
	} else {
		if async {
			DispatchQueue.main.async(execute: block)
		} else {
			DispatchQueue.main.sync(execute: block)
		}
	}
}

public func OnBackgroundQueue(async: Bool = true, after: TimeInterval? = nil, _ block: @escaping () -> Void) {
	if let after = after {
		DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + after, execute: block)
	} else {
		if async {
			DispatchQueue.global(qos: .background).async(execute: block)
		} else {
			DispatchQueue.global(qos: .background).sync(execute: block)
		}
	}
}
