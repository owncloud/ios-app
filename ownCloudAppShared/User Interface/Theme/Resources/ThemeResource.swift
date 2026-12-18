//
//  ThemeResource.swift
//  ownCloud
//
//  Created by Felix Schwarz on 12.04.18.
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

import UIKit

typealias ThemeResourceIdentifier = String

public class ThemeResource : NSObject {
	var identifier : ThemeResourceIdentifier?

	internal var _sourceResource : Any?
	var sourceResource : Any? {
		set(resource) {
			OCSynchronized(self) {
				_sourceResource = resource
			}
		}

		get {
			OCSynchronized(self) {
				if _sourceResource == nil {
					_sourceResource = self.load()
				}
			}

			return _sourceResource
		}
	}

	/// Synchronous way to retrieve the resource, with all computations applied
	var _resource : Any?
	public func resource(for theme: Theme) -> Any? {
		var result : Any?

		OCSynchronized(self) {
			if _resource == nil {
				_resource = applyThemeToResource(theme: theme, collection: theme.activeCollection, source: self.sourceResource)
			}

			result = _resource
		}

		return result
	}

	/// Asynchronous way to retrieve the resource on the main thread, with all computations applied. If the resource is already available, the completion handler will be called immediately (on the thread it was called from).
	public func asyncResource(for theme: Theme, _ completion: @escaping ((_ resource : Any?) -> Void)) {
		OCSynchronized(self) {
			if _resource != nil {
				completion(_resource)
			} else {
				DispatchQueue.global(qos: .userInteractive).async {
					let requestedResource : Any? = self.resource(for: theme)

					OnMainThread {
						completion(requestedResource)
					}
				}
			}
		}
	}

	/// Received a memory warning from the OS => free as much memory as possible
	func didReceiveMemoryWarning() {
		OCSynchronized(self) {
			_sourceResource = nil
			_resource = nil
		}
	}

	/// Called when the resource has not yet been loaded into memory. Implementations are expected to load the resource and return it (subclass this)
	func load() -> Any? {
		return nil
	}

	/// Called when the theme changed, in order to flush cached resources (subclass this as needed, releases _resource by default)
	func flushThemedResources() {
		OCSynchronized(self) {
			_resource = nil
		}
	}

	/// Called when no themed version of the resource has yet been created (subclass this)
	public func applyThemeToResource(theme: Theme, collection: ThemeCollection, source: Any?) -> Any? {
		return source
	}
}

extension ThemeResource : Themeable {
	public func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		flushThemedResources()
	}
}
