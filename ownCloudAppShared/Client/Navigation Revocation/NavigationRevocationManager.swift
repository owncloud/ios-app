//
//  NavigationRevocationManager.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 22.11.22.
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

open class NavigationRevocationManager: NSObject {
	var actions: NSHashTable<NavigationRevocationAction>

	public static var shared : NavigationRevocationManager = {
		return NavigationRevocationManager()
	}()

	override init() {
		self.actions = NSHashTable<NavigationRevocationAction>.weakObjects()
	}

	open func register(action: NavigationRevocationAction) {
		OCSynchronized(self) {
			actions.add(action)
		}
	}

	open func unregister(action: NavigationRevocationAction) {
		OCSynchronized(self) {
			actions.remove(action)
		}
	}

	open func handle(event: NavigationRevocationEvent) {
		OCSynchronized(self) {
			for action in self.actions.allObjects {
				if action.handle(event: event) {
					self.actions.remove(action)
				}
			}
		}
	}
}
