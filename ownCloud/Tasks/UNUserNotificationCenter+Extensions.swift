//
//  UNUserNotificationCenter+Extensions.swift
//  ownCloud
//
//  Created by Michael Neuwert on 31.05.20.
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

import UserNotifications
import ownCloudApp

extension UNUserNotificationCenter {
	class func postLocalNotification(with identifier:String, title:String, body:String?, after:TimeInterval = 0.5, completion:((Error?) -> Void)? = nil) {
		NotificationManager.shared.getNotificationSettings(completionHandler: { (settings) in
			if settings.authorizationStatus == .authorized {
				let content = UNMutableNotificationContent()

				content.title = title

				if let body = body {
					content.body = body
				}

				let trigger = UNTimeIntervalNotificationTrigger(timeInterval: after, repeats: false)

				let request = UNNotificationRequest(identifier: identifier,
							  content: content, trigger: trigger)

				NotificationManager.shared.add(request, withCompletionHandler: { (error) in
					completion?(error)
				})
			}
		})
	}
}
