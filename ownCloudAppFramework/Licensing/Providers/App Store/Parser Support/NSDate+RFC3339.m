//
//  NSDate+RFC3339.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 03.12.19.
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

#import "NSDate+RFC3339.h"

@implementation NSDate (RFC3339)

+ (NSDate *)dateFromRFC3339DateString:(NSString *)dateString
{
	static dispatch_once_t onceToken = 0;
	static NSDateFormatter *rfc3339DateFormatter;
	static NSDateFormatter *rfc3339DateFormatterWithMicroseconds;
	NSDate *parsedDate = nil;

	dispatch_once(&onceToken, ^{
		NSLocale *posixLocale;

		if ((posixLocale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"]) != nil)
		{
			rfc3339DateFormatter = [[NSDateFormatter alloc] init];
			rfc3339DateFormatter.locale = posixLocale;
			rfc3339DateFormatter.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
			rfc3339DateFormatter.dateFormat = @"yyyy'-'MM'-'dd'T'HH':'mm':'ssZZZ";

			// Safeguard against receipts with higher precision as reported here: https://twitter.com/depth42/status/1314179664005525504?s=20
			rfc3339DateFormatterWithMicroseconds = [[NSDateFormatter alloc] init];
			rfc3339DateFormatterWithMicroseconds.locale = posixLocale;
			rfc3339DateFormatterWithMicroseconds.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
			rfc3339DateFormatterWithMicroseconds.dateFormat = @"yyyy'-'MM'-'dd'T'HH':'mm':'ss'.'SSSSZZZ";
		}
	});

	if (rfc3339DateFormatter != nil)
	{
		NSRange timezoneDelimiterRange;

		timezoneDelimiterRange = [dateString rangeOfString:@"+"];
		if (timezoneDelimiterRange.location == NSNotFound)
		{
			if ([dateString length] > 10)
			{
				timezoneDelimiterRange = [dateString rangeOfString:@"-" options:0 range:NSMakeRange(10, [dateString length]-10)];
			}
		}

		if (timezoneDelimiterRange.location != NSNotFound)
		{
			dateString = [dateString stringByReplacingOccurrencesOfString:@":" withString:@"" options:0 range:NSMakeRange(timezoneDelimiterRange.location, [dateString length]-timezoneDelimiterRange.location)];
		}

		if ((parsedDate = [rfc3339DateFormatter dateFromString:dateString]) == nil)
		{
			parsedDate = [rfc3339DateFormatterWithMicroseconds dateFromString:dateString];
		}
	}

	return (parsedDate);
}

@end
