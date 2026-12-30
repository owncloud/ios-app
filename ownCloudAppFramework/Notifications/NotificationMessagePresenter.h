//
//  NotificationMessagePresenter.h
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

#import <ownCloudSDK/ownCloudSDK.h>
#import "NotificationManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface NotificationMessagePresenter : OCMessagePresenter <NotificationResponseHandler>

@property(strong,readonly) OCBookmarkUUID bookmarkUUID;

- (instancetype)initForBookmarkUUID:(OCBookmarkUUID)bookmarkUUID;

@end

extern NSNotificationName NotificationMessagePresenterShowMessageNotification; //!< Posted if a user taps on a notification, with the OCMessage as Notification.object

NS_ASSUME_NONNULL_END
