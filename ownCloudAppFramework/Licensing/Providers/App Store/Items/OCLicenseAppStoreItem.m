//
//  OCLicenseAppStoreItem.m
//  ownCloud
//
//  Created by Felix Schwarz on 25.11.19.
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

#ifndef DISABLE_APPSTORE_LICENSING

#import "OCLicenseAppStoreItem.h"

@implementation OCLicenseAppStoreItem

+ (instancetype)trialWithAppStoreIdentifier:(OCLicenseAppStoreProductIdentifier)identifier trialDuration:(OCLicenseDuration *)trialDuration productIdentifier:(OCLicenseProductIdentifier)productIdentifier
{
	return ([[self alloc] initWithType:OCLicenseTypeTrial identifier:identifier productIdentifier:productIdentifier trialDuration:trialDuration]);
}

+ (instancetype)nonConsumableIAPWithAppStoreIdentifier:(OCLicenseAppStoreProductIdentifier)identifier productIdentifier:(OCLicenseProductIdentifier)productIdentifier
{
	return ([[self alloc] initWithType:OCLicenseTypePurchase identifier:identifier productIdentifier:productIdentifier trialDuration:nil]);
}

+ (instancetype)subscriptionWithAppStoreIdentifier:(OCLicenseAppStoreProductIdentifier)identifier productIdentifier:(OCLicenseProductIdentifier)productIdentifier trialDuration:(OCLicenseDuration *)trialDuration
{
	return ([[self alloc] initWithType:OCLicenseTypeSubscription identifier:identifier productIdentifier:productIdentifier trialDuration:trialDuration]);
}

- (instancetype)initWithType:(OCLicenseType)type identifier:(OCLicenseAppStoreProductIdentifier)identifier productIdentifier:(OCLicenseProductIdentifier)productIdentifier trialDuration:(OCLicenseDuration *)trialDuration
{
	if ((self = [self init]) != nil)
	{
		_type = type;
		_identifier = identifier;
		_productIdentifier = productIdentifier;

		_trialDuration = trialDuration;
	}

	return (self);
}

@end

#endif /* DISABLE_APPSTORE_LICENSING */
