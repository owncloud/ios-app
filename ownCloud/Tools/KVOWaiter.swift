//
//  KVOWaiter.swift
//  ownCloud
//
//  Created by Felix Schwarz on 11.06.19.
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

class KVOWaiter<T, V>: NSObject where T : NSObject {
	var observation : NSKeyValueObservation?

	private var objcAssociationHandle = 1

	@discardableResult init(observe obj: T, keyPath: KeyPath<T, V>, condition: @escaping (T) -> Bool, action: @escaping () -> Void) {
		super.init()

		let performCheck : (_ obj: T) -> Void = { [weak self] (obj) in
			if condition(obj) {
				action()

				if let self = self {
					objc_setAssociatedObject(obj, &self.objcAssociationHandle, nil, .OBJC_ASSOCIATION_RETAIN)
				}
			}
		}

		objc_setAssociatedObject(obj, &objcAssociationHandle, self, .OBJC_ASSOCIATION_RETAIN)

		observation = obj.observe(keyPath) { (obj, _) in
			performCheck(obj)
		}

		performCheck(obj)
	}

	deinit {
		observation?.invalidate()
	}
}
