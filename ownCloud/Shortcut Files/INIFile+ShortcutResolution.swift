//
//  INIFile+ShortcutResolution.swift
//  ownCloud
//
//  Created by Felix Schwarz on 16.04.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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
import ownCloudAppShared

public extension INIFile {
	static func resolveShortcutFile(at fileURL: URL, core: OCCore, result handler: @escaping (_ error: Error?, _ url: URL?, _ item: OCItem?) -> Void) {
		if let data = try? Data(contentsOf: fileURL) {
			if let url = INIFile(with: data).url {
				if url.privateLinkItemID != nil {
					core.retrieveItem(forPrivateLink: url, completionHandler: { error, item in
						var effectiveError = error

						if let nsError = error as? NSError, nsError.isOCError(withCode: .itemDestinationNotFound) {
							effectiveError = NSError(domain: OCErrorDomain, code: Int(OCError.itemDestinationNotFound.rawValue), userInfo: [NSLocalizedDescriptionKey : OCLocalizedString("The destination this shortcut points to could not be found. It may have been deleted or you may not have access to it.", nil)])
						}

						if effectiveError == nil, item != nil {
							switch OpenShortcutFileAction.openShortcutMode {
								case .linksOnly, .none:
									effectiveError = NSError(domain: OCErrorDomain, code: Int(OCError.itemDestinationNotFound.rawValue), userInfo: [NSLocalizedDescriptionKey : OCLocalizedString("The shortcut points to another item, but the configuration of this app prohibits opening it.", nil)])

								default: break
							}
						}

						OnMainThread {
							handler(effectiveError, (item != nil) ? nil : url, item)
						}
					})
				} else {
					var effectiveError: Error?

					switch OpenShortcutFileAction.openShortcutMode {
						case .itemsOnly, .none:
							effectiveError = NSError(domain: OCErrorDomain, code: Int(OCError.itemDestinationNotFound.rawValue), userInfo: [NSLocalizedDescriptionKey : OCLocalizedString("The shortcut points to a URL, but the configuration of this app prohibits opening it.", nil)])

						default: break
					}

					OnMainThread {
						handler(effectiveError, url, nil)
					}
				}
			} else {
				handler(NSError(ocError: .privateLinkInvalidFormat), nil, nil)
			}
		} else {
			handler(NSError(ocError: .fileNotFound), nil, nil)
		}
	}
}
