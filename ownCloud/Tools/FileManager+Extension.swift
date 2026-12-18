//
//  FileManager+Extension.swift
//  ownCloud
//
//  Created by Michael Neuwert on 08.05.2019.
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

import Foundation

extension FileManager {
	func calculateDirectorySize(at url:URL, completion:@escaping (_ sizeInBytes:Int64?) -> Void) {
		DispatchQueue.global(qos: .background).async {
			let enumerator = self.enumerator(at: url, includingPropertiesForKeys: [URLResourceKey.fileSizeKey], options: [.skipsHiddenFiles])

			var totalSize:Int64?
			if enumerator != nil {
				totalSize = 0
				for case let fileURL as URL in enumerator! {
					if let fileAttrs = try? self.attributesOfItem(atPath: fileURL.path) {
						if let size = (fileAttrs[FileAttributeKey.size] as? NSNumber)?.int64Value {
							totalSize! += size
						}
					}
				}
			}

			completion(totalSize)
		}
	}

	func availableFreeStorageSpace() -> Int64 {
		var bytesAvailable: Int64 = -1
		if let attributes = try? self.attributesOfFileSystem(forPath: "/") {
			if let value = attributes[FileAttributeKey.systemFreeSize] as? NSNumber {
				bytesAvailable = value.int64Value
			}
		}
		return bytesAvailable
	}
}
