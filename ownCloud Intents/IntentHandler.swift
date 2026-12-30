//
//  IntentHandler.swift
//  SiriKit
//
//  Created by Matthias Hühne on 23.07.19.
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

import Intents
import ownCloudAppShared

class IntentHandler: INExtension {

	override func handler(for intent: INIntent) -> Any {
		if intent is GetAccountsIntent {
			return GetAccountsIntentHandler()
		} else if intent is GetAccountIntent {
			return GetAccountIntentHandler()
		} else if intent is GetDirectoryListingIntent {
			return GetDirectoryListingIntentHandler()
		} else if intent is GetFileIntent {
			return GetFileIntentHandler()
		} else if intent is SaveFileIntent {
			return SaveFileIntentHandler()
		} else if intent is CreateFolderIntent {
			return CreateFolderIntentHandler()
		} else if intent is GetFileInfoIntent {
			return GetFileInfoIntentHandler()
		} else if intent is PathExistsIntent {
			return PathExistsIntentHandler()
		} else if intent is DeletePathItemIntent {
			return DeletePathItemIntentHandler()
		}

		fatalError("Unhandled intent type: \(intent)")
    }
}
