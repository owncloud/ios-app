//
//  NotificationMessagePresenter.m
//  ownCloud
//
//  Created by Felix Schwarz on 26.03.20.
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

#import <UIKit/UIKit.h>
#import <UserNotifications/UserNotifications.h>

#import "NotificationMessagePresenter.h"
#import "OCBookmark+AppExtensions.h"

@implementation NotificationMessagePresenter

- (instancetype)initForBookmarkUUID:(OCBookmarkUUID)bookmarkUUID
{
	if ((self = [super init]) != nil)
	{
		self.identifier = [@"localNotification" stringByAppendingFormat:@".%@", bookmarkUUID.UUIDString];
		_bookmarkUUID = bookmarkUUID;
	}

	return (self);
}

- (OCMessagePresentationPriority)presentationPriorityFor:(OCMessage *)message
{
	if ((message.localizedTitle != nil) && (message.choices != nil) && [message.bookmarkUUID isEqual:_bookmarkUUID])
	{
		return (OCMessagePresentationPriorityDefault);
	}

	return (OCMessagePresentationPriorityWontPresent);
}

- (void)present:(OCMessage *)message completionHandler:(void (^)(OCMessagePresentationResult, OCMessageChoice * _Nullable))completionHandler
{
	[NotificationManager.sharedNotificationManager requestAuthorizationWithOptions:(UNAuthorizationOptionAlert + UNAuthorizationOptionSound) completionHandler:^(BOOL granted, NSError * _Nullable error) {
		if (granted)
		{
			UNMutableNotificationContent *content = [UNMutableNotificationContent new];

			if (message.categoryIdentifier != nil)
			{
				content.categoryIdentifier = message.categoryIdentifier;
			}

			OCBookmark *bookmark;

			if ((OCBookmarkManager.sharedBookmarkManager.bookmarks.count > 1) &&
			    (((bookmark = [OCBookmarkManager.sharedBookmarkManager bookmarkForUUID:message.bookmarkUUID]) != nil) &&
			     (bookmark.shortName != nil))
			   )
			{
				content.title = bookmark.shortName;
				content.subtitle = message.localizedTitle;
			}
			else
			{
				content.title = message.localizedTitle;
			}

			if (message.localizedDescription != nil)
			{
				content.body = message.localizedDescription;
			}

			UNNotificationRequest *request;

			request = [UNNotificationRequest requestWithIdentifier:ComposeNotificationIdentifier(NotificationMessagePresenter, message.uuid.UUIDString) content:content trigger:nil];

			[NotificationManager.sharedNotificationManager addNotificationRequest:request withCompletionHandler:^(NSError * _Nonnull error) {
				OCLogDebug(@"Notification error: %@", error);

				completionHandler(((error == nil) ? (OCMessagePresentationResultDidPresent|OCMessagePresentationResultRequiresEndNotification) : OCMessagePresentationResultDidNotPresent), nil);
			}];
		}
	}];
}

- (void)endPresentationOfMessage:(OCMessage *)message
{
	NSString *notificationIdentifier;

	if ((notificationIdentifier = ComposeNotificationIdentifier(NotificationMessagePresenter, message.uuid.UUIDString)) != nil)
	{
		[UNUserNotificationCenter.currentNotificationCenter removePendingNotificationRequestsWithIdentifiers:@[ notificationIdentifier ]];
		[UNUserNotificationCenter.currentNotificationCenter removeDeliveredNotificationsWithIdentifiers:@[ notificationIdentifier ]];
	}
}

+ (void)handleNotificationCenter:(nonnull UNUserNotificationCenter *)center response:(nonnull UNNotificationResponse *)response identifier:(nonnull NSString *)identifier completionHandler:(nonnull dispatch_block_t)completionHandler
{
	OCMessageUUID messageUUID;

	if ((messageUUID = [[NSUUID alloc] initWithUUIDString:identifier]) != nil)
	{
		OCMessage *message;

		if ((message = [OCMessageQueue.globalQueue messageWithUUID:messageUUID]) != nil)
		{
			if ([response.actionIdentifier isEqual:UNNotificationDefaultActionIdentifier])
			{
				// User tapped notification
				OCLogDebug(@"User tapped notification %@", message);
				[NSNotificationCenter.defaultCenter postNotificationName:NotificationMessagePresenterShowMessageNotification object:message];
			}
			else if ([response.actionIdentifier isEqual:UNNotificationDismissActionIdentifier])
			{
				// User dismissed notification
				OCLogDebug(@"User dismissed notification %@", message);
			}
			else
			{
				// User made a choice
				for (OCMessageChoice *choice in message.choices)
				{
					if ([choice.identifier isEqual:response.actionIdentifier])
					{
						[OCMessageQueue.globalQueue resolveMessage:message withChoice:choice];
					}
				}
			}
		}
	}

	completionHandler();
}

@end

NSNotificationName NotificationMessagePresenterShowMessageNotification = @"NotificationMessagePresenterShowMessage";
