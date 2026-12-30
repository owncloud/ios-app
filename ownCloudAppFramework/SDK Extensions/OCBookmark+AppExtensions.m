//
//  OCBookmark+AppExtensions.m
//  ownCloud
//
//  Created by Felix Schwarz on 08.07.20.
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

#import "OCBookmark+AppExtensions.h"

static OCBookmarkUserInfoKey OCBookmarkUserInfoKeyDisplayName = @"OCBookmarkDisplayName";

@implementation OCBookmark (AppExtensions)

- (NSString *)displayName
{
	if (self.userDisplayName != nil)
	{
		return (self.userDisplayName);
	}

	return ((NSString *)self.userInfo[OCBookmarkUserInfoKeyDisplayName]);
}

- (NSString *)shortName
{
	if (self.name != nil)
	{
		return (self.name);
	}
	else
	{
		NSString *userNamePrefix = @"";
		NSString *userDisplayName = nil, *userName = nil;

		if (((userDisplayName = self.userDisplayName) != nil) && (userDisplayName.length > 0))
		{
			userNamePrefix = [userDisplayName stringByAppendingString:@"@"];
		}
		else if (((userDisplayName = self.displayName) != nil) && (userDisplayName.length > 0))
		{
			userNamePrefix = [userDisplayName stringByAppendingString:@"@"];
		}

		if ((userNamePrefix.length == 0) && ((userName = self.userName) != nil) && (userName.length > 0))
		{
			userNamePrefix = [userName stringByAppendingString:@"@"];
		}

		if (self.url.host != nil)
		{
			return ([userNamePrefix stringByAppendingString:self.url.host]);
		}
		else if (self.url.host != nil)
		{
			return (userNamePrefix);
		}
		else
		{
			return (userNamePrefix);
		}
	}
}

@end
