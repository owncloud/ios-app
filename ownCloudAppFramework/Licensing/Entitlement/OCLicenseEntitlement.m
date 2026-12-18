//
//  OCLicenseEntitlement.m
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

#import "OCLicenseEntitlement.h"

@implementation OCLicenseEntitlement

+ (instancetype)entitlementWithIdentifier:(nullable OCLicenseEntitlementIdentifier)identifier forProduct:(OCLicenseProductIdentifier)productIdentifier type:(OCLicenseType)type valid:(BOOL)valid expiryDate:(nullable NSDate *)expiryDate applicability:(nullable OCLicenseEntitlementEnvironmentApplicableRule)applicability
{
	OCLicenseEntitlement *entitlement = [self new];

	entitlement.identifier = identifier;
	entitlement.productIdentifier = productIdentifier;
	entitlement.type = type;
	entitlement.valid = valid;
	entitlement.expiryDate = expiryDate;
	entitlement.environmentApplicableRule = applicability;

	return (entitlement);
}

- (BOOL)valid
{
	// Check expiry date
	if (_valid && (self.expiryDate != nil) && ([self.expiryDate timeIntervalSinceNow] < 0))
	{
		// Entitlement has expired => no longer valid
		return (NO);
	}

	// Return the value for .valid that's been set
	return (_valid);
}

- (BOOL)isApplicableInEnvironment:(OCLicenseEnvironment *)environment
{
	if (self.environmentApplicableRule != nil)
	{
		if (environment == nil)
		{
			// Not applicable to any environment if there's an environment applicability rule but no environment to check against
			return (NO);
		}
		else
		{
			NSPredicate *predicate = [NSPredicate predicateWithFormat:self.environmentApplicableRule, nil];

			return ([predicate evaluateWithObject:environment]);
		}
	}

	return (YES);
}

- (NSDate *)nextStatusChangeDate
{
	if (_nextStatusChangeDate != nil)
	{
		return (_nextStatusChangeDate);
	}

	return (self.expiryDate);
}

- (OCLicenseAuthorizationStatus)authorizationStatusInEnvironment:(OCLicenseEnvironment *)environment
{
	// Check expiry date
	if ((self.expiryDate != nil) && ([self.expiryDate timeIntervalSinceNow] < 0))
	{
		// Entitlement has an expiry date that's in the past => expired
		return (OCLicenseAuthorizationStatusExpired);
	}

	// Check validity
	if (self.valid)
	{
		// Check applicability
		if ([self isApplicableInEnvironment:environment])
		{
			// Entitlement is valid and applicable to environment => granted
			return (OCLicenseAuthorizationStatusGranted);
		}
	}

	// No valid, non-expired and applicable
	return (OCLicenseAuthorizationStatusDenied);
}

- (NSString *)description
{
	return ([NSString stringWithFormat:@"<%@: %p, identifier: %@, productIdentifier: %@, type: %lu, valid: %d, expiryDate: %@, environmentApplicableRule: %@>", NSStringFromClass(self.class), self, _identifier, _productIdentifier, (unsigned long)_type, _valid, _expiryDate, _environmentApplicableRule]);
}

@end
