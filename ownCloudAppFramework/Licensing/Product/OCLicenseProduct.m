//
//  OCLicenseProduct.m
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

#import "OCLicenseProduct.h"
#import "OCLicenseManager+Internal.h"

@implementation OCLicenseProduct

+ (instancetype)productWithIdentifier:(OCLicenseProductIdentifier)identifier name:(NSString *)localizedName description:(nullable NSString *)localizedDescription contents:(NSArray<OCLicenseFeatureIdentifier> *)contents
{
	return ([[self alloc] initWithIdentifier:identifier name:localizedName description:localizedDescription contents:contents]);
}

- (instancetype)initWithIdentifier:(OCLicenseProductIdentifier)identifier name:(NSString *)localizedName description:(nullable NSString *)localizedDescription contents:(NSArray<OCLicenseFeatureIdentifier> *)contents
{
	if ((self = [super init]) != nil)
	{
		_identifier = identifier;

		_localizedName = localizedName;
		_localizedDescription = localizedDescription;

		_contents = contents;
	}

	return (self);
}

- (NSArray<OCLicenseEntitlement *> *)entitlements
{
	@synchronized(self)
	{
		if (_entitlements == nil)
		{
			_entitlements = [self.manager _entitlementsForProduct:self];
		}

		return (_entitlements);
	}
}

#pragma mark - Tools
+ (NSString *)stringForType:(OCLicenseType)type
{
	// Convenience method for debugging purposes/logging - no user-facing strings
	switch (type)
	{
		case OCLicenseTypeNone:
			return (@"none");
		break;

		case OCLicenseTypeTrial:
			return (@"trial");
		break;

		case OCLicenseTypePurchase:
			return (@"purchase");
		break;

		case OCLicenseTypeSubscription:
			return (@"subscription");
		break;
	}

	return (@"unknown");
}

@end
