//
//  OCLicenseFeature.m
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

#import "OCLicenseFeature.h"
#import "OCLicenseProduct.h"

@implementation OCLicenseFeature

+ (instancetype)featureWithIdentifier:(OCLicenseFeatureIdentifier)identifier
{
	return ([[self alloc] initWithIdentifier:identifier name:nil description:nil]);
}

+ (instancetype)featureWithIdentifier:(OCLicenseFeatureIdentifier)identifier name:(NSString *)localizedName description:(NSString *)localizedDescription
{
	return ([[self alloc] initWithIdentifier:identifier name:localizedName description:localizedDescription]);
}

- (instancetype)initWithIdentifier:(OCLicenseFeatureIdentifier)identifier name:(NSString *)localizedName description:(NSString *)localizedDescription
{
	if ((self = [super init]) != nil)
	{
		_identifier = identifier;
		_localizedName = localizedName;
		_localizedDescription = localizedDescription;
	}

	return (self);
}

- (NSArray<OCLicenseEntitlement *> *)entitlements
{
	@synchronized(self)
	{
		if (_entitlements == nil)
		{
			NSMutableArray<OCLicenseEntitlement *> *entitlements = [NSMutableArray new];

			for (OCLicenseProduct *product in self.containedInProducts)
			{
				if (product.entitlements != nil)
				{
					[entitlements addObjectsFromArray:product.entitlements];
				}
			}

			if (entitlements.count > 0)
			{
				_entitlements = entitlements;
			}
		}

		return (_entitlements);
	}
}

@end
