//
//  OCLicenseDuration.m
//  ownCloud
//
//  Created by Felix Schwarz on 04.12.19.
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

#import <ownCloudSDK/ownCloudSDK.h>
#import "OCLicenseDuration.h"

@implementation OCLicenseDuration

- (instancetype)initWithUnit:(OCLicenseDurationUnit)unit length:(OCLicenseDurationLength)length
{
	if ((self = [super init]) != nil)
	{
		_unit = unit;
		_length = length;
	}

	return (self);
}

- (NSTimeInterval)duration
{
	switch (_unit)
	{
		case OCLicenseDurationUnitDay:
			return (24 * 3600 * _length);
		break;

		case OCLicenseDurationUnitWeek:
			return (7 * 24 * 3600 * _length);
		break;

		case OCLicenseDurationUnitMonth:
			return (30 * 24 * 3600 * _length);
		break;

		case OCLicenseDurationUnitYear:
			return (365 * 24 * 3600 * _length);
		break;

		case OCLicenseDurationUnitNone:
		break;
	}

	return (0);
}

- (NSString *)localizedDescription
{
	NSString *format = nil;

	switch (_unit)
	{
		case OCLicenseDurationUnitDay:
			if (_length == 1)
			{
				format = OCLocalizedString(@"day", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu days", nil);
			}
		break;

		case OCLicenseDurationUnitWeek:
			if (_length == 1)
			{
				format = OCLocalizedString(@"week", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu weeks", nil);
			}
		break;

		case OCLicenseDurationUnitMonth:
			if (_length == 1)
			{
				format = OCLocalizedString(@"month", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu months", nil);
			}
		break;

		case OCLicenseDurationUnitYear:
			if (_length == 1)
			{
				format = OCLocalizedString(@"year", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu years", nil);
			}
		break;

		case OCLicenseDurationUnitNone:
		break;
	}

	if (format != nil)
	{
		return ([NSString stringWithFormat:format, _length]);
	}

	return (@"unknown");
}

- (NSString *)localizedDescriptionSingular
{
	NSString *format = nil;

	switch (_unit)
	{
		case OCLicenseDurationUnitDay:
			if (_length == 1)
			{
				format = OCLocalizedString(@"day", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu day", nil);
			}
		break;

		case OCLicenseDurationUnitWeek:
			if (_length == 1)
			{
				format = OCLocalizedString(@"week", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu week", nil);
			}
		break;

		case OCLicenseDurationUnitMonth:
			if (_length == 1)
			{
				format = OCLocalizedString(@"month", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu month", nil);
			}
		break;

		case OCLicenseDurationUnitYear:
			if (_length == 1)
			{
				format = OCLocalizedString(@"year", nil);
			}
			else
			{
				format = OCLocalizedString(@"%lu year", nil);
			}
		break;

		case OCLicenseDurationUnitNone:
		break;
	}

	if (format != nil)
	{
		return ([NSString stringWithFormat:format, _length]);
	}

	return (@"unknown");
}

- (NSDate *)dateWithDurationAddedTo:(NSDate *)date
{
	// TODO: Create more sophisticated implementation that computes the _precise_ date, so that 1 Jan + 1 month = 1 Feb, 10 Feb 2019 + 1 year = 10 Feb 2020
	return ([date dateByAddingTimeInterval:self.duration]);
}

@end

#ifndef DISABLE_APPSTORE_LICENSING

@implementation SKProductSubscriptionPeriod (OCLicenseDuration)

- (nullable OCLicenseDuration *)licenseDuration
{
	OCLicenseDurationUnit unit = OCLicenseDurationUnitNone;

	switch (self.unit)
	{
		case SKProductPeriodUnitDay:
			unit = OCLicenseDurationUnitDay;
		break;

		case SKProductPeriodUnitWeek:
			unit = OCLicenseDurationUnitWeek;
		break;

		case SKProductPeriodUnitMonth:
			unit = OCLicenseDurationUnitMonth;
		break;

		case SKProductPeriodUnitYear:
			unit = OCLicenseDurationUnitYear;
		break;
	}

	if (unit !=  OCLicenseDurationUnitNone)
	{
		return ([[OCLicenseDuration alloc] initWithUnit:unit length:self.numberOfUnits]);
	}

	return (nil);
}

@end

#endif /* DISABLE_APPSTORE_LICENSING */
