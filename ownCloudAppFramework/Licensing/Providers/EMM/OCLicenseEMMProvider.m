//
//  OCLicenseEMMProvider.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 18.05.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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

#import "OCLicenseEMMProvider.h"

@implementation OCLicenseEMMProvider

#pragma mark - Init
- (instancetype)initWithUnlockedProductIdentifiers:(NSArray<OCLicenseProductIdentifier> *)unlockedProductIdentifiers
{
	if ((self = [super initWithIdentifier:OCLicenseProviderIdentifierEMM]) != nil)
	{
		_unlockedProductIdentifiers = unlockedProductIdentifiers;
		self.localizedName = OCLocalizedString(@"EMM", nil);
	}

	return (self);
}

+ (BOOL)isEMMVersion
{
	NSBundle *appBundle;

	if ((appBundle = NSBundle.mainBundle) != nil)
	{
		if ([appBundle.bundleURL.pathExtension isEqual:@"appex"])
		{
			// Find container app bundle (ownCloud.app/PlugIns/Extension.appex)
			appBundle = [NSBundle bundleWithURL:appBundle.bundleURL.URLByDeletingLastPathComponent.URLByDeletingLastPathComponent];
		}

		return (
			[appBundle.bundleIdentifier hasSuffix:@".emm"] || // BundleID of the main bundle ending in ".emm"
			[appBundle.bundleIdentifier hasSuffix:@"-emm"]    // BundleID of the main bundle ending in "-emm"
			);
	}
	
	return NO;
}

- (void)startProvidingWithCompletionHandler:(OCLicenseProviderCompletionHandler)completionHandler
{
	if (OCLicenseEMMProvider.isEMMVersion)
	{
		NSMutableArray<OCLicenseEntitlement *> *entitlements = [NSMutableArray new];

		for (OCLicenseProductIdentifier productIdentifier in self.unlockedProductIdentifiers)
		{
			OCLicenseEntitlement *entitlement;

			entitlement = [OCLicenseEntitlement entitlementWithIdentifier:nil forProduct:productIdentifier type:OCLicenseTypePurchase valid:YES expiryDate:nil applicability:nil]; // Valid entitlement for all environments

			[entitlements addObject:entitlement];
		}

		self.entitlements = (entitlements.count > 0) ? entitlements : nil;
	}

	completionHandler(self, nil);
}

@end

OCLicenseProviderIdentifier OCLicenseProviderIdentifierEMM = @"emm";
