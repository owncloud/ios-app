//
//  NSString+ByteCountParser.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 30.03.21.
//  Copyright © 2021 ownCloud GmbH. All rights reserved.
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

#import "NSString+ByteCountParser.h"

@implementation NSString (ByteCountParser)

- (nullable NSNumber *)byteCountNumber
{
	NSNumber *byteCountNumber = nil;
	NSString *lcString = self.lowercaseString, *bcString = nil;
	NSUInteger multiplier = 0;

	if ([lcString hasSuffix:@"tb"])
	{
		bcString = [lcString substringToIndex:self.length-2];
		multiplier = 1000000000000;
	}
	else if ([lcString hasSuffix:@"tib"])
	{
		bcString = [lcString substringToIndex:self.length-3];
		multiplier = 1099511627776;
	}
	else if ([lcString hasSuffix:@"gb"])
	{
		bcString = [lcString substringToIndex:self.length-2];
		multiplier = 1000000000;
	}
	else if ([lcString hasSuffix:@"gib"])
	{
		bcString = [lcString substringToIndex:self.length-3];
		multiplier = 1073741824;
	}
	else if ([lcString hasSuffix:@"mb"])
	{
		bcString = [lcString substringToIndex:self.length-2];
		multiplier = 1000000;
	}
	else if ([lcString hasSuffix:@"mib"])
	{
		bcString = [lcString substringToIndex:self.length-3];
		multiplier = 1048576;
	}
	else if ([lcString hasSuffix:@"kb"])
	{
		bcString = [lcString substringToIndex:self.length-2];
		multiplier = 1000;
	}
	else if ([lcString hasSuffix:@"kib"])
	{
		bcString = [lcString substringToIndex:self.length-3];
		multiplier = 1024;
	}
	else if ([lcString hasSuffix:@"b"])
	{
		bcString = [lcString substringToIndex:self.length-1];
		multiplier = 1;
	}
	else if (lcString.length > 0)
	{
		bcString = lcString;
		multiplier = 1;
	}

	if (multiplier != 0)
	{
		byteCountNumber = @(((NSUInteger)bcString.integerValue) * multiplier);
	}

	return (byteCountNumber);
}

@end
