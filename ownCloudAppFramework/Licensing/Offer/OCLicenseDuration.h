//
//  OCLicenseDuration.h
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

#import <Foundation/Foundation.h>

#ifndef DISABLE_APPSTORE_LICENSING
#import <StoreKit/StoreKit.h>
#endif /* DISABLE_APPSTORE_LICENSING */

typedef NS_ENUM(NSUInteger, OCLicenseDurationUnit)
{
	OCLicenseDurationUnitNone,

	OCLicenseDurationUnitDay,
	OCLicenseDurationUnitWeek,
	OCLicenseDurationUnitMonth,
	OCLicenseDurationUnitYear
};

typedef NSInteger OCLicenseDurationLength;

NS_ASSUME_NONNULL_BEGIN

@interface OCLicenseDuration : NSObject

@property(assign) OCLicenseDurationLength length;
@property(assign) OCLicenseDurationUnit unit;

@property(nonatomic,readonly) NSTimeInterval duration;
@property(nonatomic,readonly) NSString *localizedDescription;
@property(nonatomic,readonly) NSString *localizedDescriptionSingular;

- (instancetype)initWithUnit:(OCLicenseDurationUnit)unit length:(OCLicenseDurationLength)length;

- (NSDate *)dateWithDurationAddedTo:(NSDate *)date;

@end

#ifndef DISABLE_APPSTORE_LICENSING
@interface SKProductSubscriptionPeriod (OCLicenseDuration)

@property(readonly,nonatomic,nullable) OCLicenseDuration *licenseDuration;

@end
#endif /* DISABLE_APPSTORE_LICENSING */

NS_ASSUME_NONNULL_END
