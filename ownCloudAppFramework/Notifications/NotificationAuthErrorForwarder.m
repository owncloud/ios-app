//
//  NotificationAuthErrorForwarder.m
//  ownCloud
//
//  Created by Felix Schwarz on 30.09.20.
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

#import "NotificationAuthErrorForwarder.h"

@implementation NotificationAuthErrorForwarder

+ (void)handleNotificationCenter:(nonnull UNUserNotificationCenter *)center response:(nonnull UNNotificationResponse *)response identifier:(nonnull NSString *)identifier completionHandler:(nonnull dispatch_block_t)completionHandler
{
	if ([response.actionIdentifier isEqual:UNNotificationDefaultActionIdentifier])
	{
		OCBookmarkUUID bookmarkUUID = [[NSUUID alloc] initWithUUIDString:identifier];

		[NSNotificationCenter.defaultCenter postNotificationName:NotificationAuthErrorForwarderOpenAccount object:bookmarkUUID];
	}

	completionHandler();
}

@end

NSNotificationName NotificationAuthErrorForwarderOpenAccount = @"NotificationAuthErrorForwarderOpenAccount";
