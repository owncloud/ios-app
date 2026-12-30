//
//  OCLicenseEnvironment.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 29.10.19.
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

#import "OCLicenseEnvironment.h"

@implementation OCLicenseEnvironment

+ (instancetype)environmentWithIdentifier:(nullable OCLicenseEnvironmentIdentifier)identifier hostname:(nullable NSString *)hostname certificate:(nullable OCCertificate *)certificate attributes:(NSDictionary<OCLicenseEnvironmentAttributesKey, id> *)attributes
{
	OCLicenseEnvironment *environment = [self new];

	environment.identifier = identifier;
	environment.hostname = hostname;
	environment.certificate = certificate;
	environment.attributes = attributes;

	return (environment);
}

+ (instancetype)environmentWithBookmark:(OCBookmark *)bookmark
{
	OCLicenseEnvironment *environment = [self new];

	environment.identifier = bookmark.uuidString;
	environment.bookmarkUUID = bookmark.uuid;
	environment.bookmark = bookmark;
	environment.hostname = bookmark.url.host;
	environment.certificate = bookmark.primaryCertificate;

	return (environment);
}

- (OCBookmarkUUID)bookmarkUUID
{
	if (_bookmarkUUID == nil)
	{
		if (_bookmark.uuid != nil)
		{
			return (_bookmark.uuid);
		}

		if (_core.bookmark.uuid != nil)
		{
			return (_core.bookmark.uuid);
		}
	}

	return (_bookmarkUUID);
}

- (OCBookmark *)bookmark
{
	if (_bookmark == nil)
	{
		if (_core.bookmark != nil)
		{
			return (_core.bookmark);
		}

		if (_bookmarkUUID != nil)
		{
			return ([OCBookmarkManager.sharedBookmarkManager bookmarkForUUID:_bookmarkUUID]);
		}
	}

	return (_bookmark);
}

@end
