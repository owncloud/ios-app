//
//  NSNumber+OCSyncAnchorData.m
//  ownCloud File Provider
//
//  Created by Felix Schwarz on 18.07.18.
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

#import "NSNumber+OCSyncAnchorData.h"
#import <ownCloudSDK/ownCloudSDK.h>

@implementation NSNumber (OCSyncAnchorData)

+ (instancetype)numberFromSyncAnchorData:(NSFileProviderSyncAnchor)syncAnchor
{
	NSNumber *syncAnchorNumber = nil;
	if (syncAnchor != nil)
	{
		NSError *error = nil;

		if ((syncAnchorNumber = [NSKeyedUnarchiver unarchivedObjectOfClass:NSNumber.class fromData:syncAnchor error:&error]) == nil)
		{
			OCLogError(@"Error decoding sync anchor number: %@", error);
		}
	}

	return (syncAnchorNumber);
}

- (NSFileProviderSyncAnchor)syncAnchorData
{
	NSData *syncAnchorData = nil;
	NSError *error = nil;

	if ((syncAnchorData = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:&error]) == nil)
	{
		OCLogError(@"Error encoding sync anchor number: %@", error);
	}

	return (syncAnchorData);
}

@end
