//
//  OCSidebarItem.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 28.02.24.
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

#import "OCSidebarItem.h"

@implementation OCSidebarItem

- (instancetype)init
{
	if ((self = [super init]) != nil)
	{
		_uuid = NSUUID.UUID.UUIDString;
	}

	return (self);
}

- (instancetype)initWithLocation:(OCLocation *)location
{
	if ((self = [self init]) != nil)
	{
		self.location = location;
	}

	return (self);
}

//! MARK: - Data item
- (OCDataItemType)dataItemType
{
	return (OCDataItemTypeSidebarItem);
}

- (OCDataItemReference)dataItemReference
{
	return (_uuid);
}

- (OCDataItemVersion)dataItemVersion
{
	return ([NSString stringWithFormat:@"%@%@", self.uuid, self.location.lastPathComponent]);
}

//! MARK: - Secure coding
+ (BOOL)supportsSecureCoding
{
	return (YES);
}

- (void)encodeWithCoder:(nonnull NSCoder *)coder
{
	[coder encodeObject:_uuid forKey:@"uuid"];
	[coder encodeObject:_location forKey:@"location"];
}

- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder
{
	if ((self = [self init]) != nil)
	{
		_uuid = [coder decodeObjectOfClass:NSString.class forKey:@"uuid"];
		_location = [coder decodeObjectOfClass:OCLocation.class forKey:@"location"];
	}

	return (self);
}

//! MARK: - Comparison
- (NSUInteger)hash
{
	return (_uuid.hash ^ _location.hash);
}

- (BOOL)isEqual:(id)object
{
	OCSidebarItem *otherSidebarItem;

	if ((otherSidebarItem = OCTypedCast(object, OCSidebarItem)) != nil)
	{
		return (OCNAIsEqual(otherSidebarItem.uuid, _uuid) &&
			OCNAIsEqual(otherSidebarItem.location, _location)
		);
	}

	return (NO);
}

@end

OCDataItemType OCDataItemTypeSidebarItem = @"sidebarItem";
