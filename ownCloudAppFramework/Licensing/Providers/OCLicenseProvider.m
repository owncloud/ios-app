//
//  OCLicenseProvider.m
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

#import "OCLicenseProvider.h"
#import "OCLicenseEntitlement.h"
#import "OCLicenseOffer.h"

@implementation OCLicenseProvider

- (instancetype)initWithIdentifier:(OCLicenseProviderIdentifier)identifier
{
	if ((self = [super init]) != nil)
	{
		_identifier = identifier;
	}

	return (self);
}

- (void)setEntitlements:(NSArray<OCLicenseEntitlement *> *)entitlements
{
	for (OCLicenseEntitlement *entitlement in _entitlements)
	{
		if ([entitlements indexOfObjectIdenticalTo:entitlement] == NSNotFound)
		{
			entitlement.provider = nil;
		}
	}

	for (OCLicenseEntitlement *entitlement in entitlements)
	{
		entitlement.provider = self;
	}

	_entitlements = entitlements;
}

- (void)setOffers:(NSArray<OCLicenseOffer *> *)offers
{
	for (OCLicenseOffer *offer in _offers)
	{
		if ([offers indexOfObjectIdenticalTo:offer] == NSNotFound)
		{
			offer.provider = nil;
		}
	}

	for (OCLicenseOffer *offer in offers)
	{
		offer.provider = self;
	}

	_offers = offers;
}

#pragma mark - Transaction access
- (void)retrieveTransactionsWithCompletionHandler:(void (^)(NSError * _Nullable, NSArray<OCLicenseTransaction *> * _Nullable))completionHandler
{
	completionHandler(nil, nil);
}

#pragma mark - Control
- (void)startProvidingWithCompletionHandler:(OCLicenseProviderCompletionHandler)completionHandler
{
	completionHandler(self, nil);
}

- (void)stopProvidingWithCompletionHandler:(OCLicenseProviderCompletionHandler)completionHandler
{
	completionHandler(self, nil);
}

#pragma mark - IAP Messages
- (nullable NSString *)inAppPurchaseMessageForFeature:(OCLicenseFeatureIdentifier)featureIdentifier
{
	return (nil);
}

#pragma mark - Storage
- (NSData *)storedData
{
	if (self.storageURL != nil)
	{
		return ([NSData dataWithContentsOfURL:self.storageURL]);
	}

	return (nil);
}

- (void)setStoredData:(NSData *)storedData
{
	if (self.storageURL != nil)
	{
		if (storedData != nil)
		{
			[storedData writeToURL:self.storageURL atomically:YES];
		}
		else
		{
			[NSFileManager.defaultManager removeItemAtURL:self.storageURL error:NULL];
		}
	}
}

@end

NSNotificationName OCLicenseProviderInAppPurchaseMessageChangedNotification = @"OCLicenseProviderInAppPurchaseMessageChanged";
