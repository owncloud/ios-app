//
//  PDFTocItem.swift
//  ownCloud
//
//  Created by Michael Neuwert on 05.10.2018.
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
import PDFKit

class PDFTocItem : Equatable {
    var label: String?
    var level: Int
    var page: PDFPage?

    init(level:Int, outline:PDFOutline) {
        self.level = level
        self.label = outline.label
        self.page = outline.destination?.page
    }

    // MARK: - Equatable
    static func == (lhs: PDFTocItem, rhs: PDFTocItem) -> Bool {
        if lhs.label == rhs.label && lhs.page == rhs.page {
            return true
        } else {
            return false
        }
    }
}
