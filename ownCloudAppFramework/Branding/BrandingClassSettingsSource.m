//
//  BrandingClassSettingsSource.m
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 11.09.20.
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

#import "BrandingClassSettingsSource.h"
#import "Branding.h"

@implementation BrandingClassSettingsSource

+ (void)load
{
	[OCClassSettings.sharedSettings insertSource:[BrandingClassSettingsSource new] before:OCClassSettingsSourceIdentifierManaged after:nil];
	[Branding.sharedBranding registerUserDefaultsDefaults];

	[OCLocaleFilterClassSettings.shared pullFromClassSettings];
}

- (OCClassSettingsSourceIdentifier)settingsSourceIdentifier
{
	return (OCClassSettingsSourceIdentifierBranding);
}

- (NSDictionary <OCClassSettingsFlatIdentifier, id> *)flatSettingsDictionary
{
	NSDictionary <OCClassSettingsFlatIdentifier, id> *flatSettingsDict = Branding.sharedBranding.brandingProperties;

	if (Branding.sharedBranding.brandingPropertiesFromLocalFile)
	{
		// Support "Configuration" dictionary only for branding properties coming from (legacy) local files
		NSDictionary <OCClassSettingsFlatIdentifier, id> *legacyConfiguration = [flatSettingsDict objectForKey:@"Configuration"];

		// If a "Configuration" dictionary is provided, use it as base layer, but copy the brandingProperties on top
		if (legacyConfiguration != nil)
		{
			NSMutableDictionary <OCClassSettingsFlatIdentifier, id> *combinedSettings;

			if ((combinedSettings = [legacyConfiguration mutableCopy]) != nil)
			{
				[combinedSettings addEntriesFromDictionary:flatSettingsDict];

				combinedSettings[@"Configuration"] = nil; // Remove "Configuration"

				flatSettingsDict = combinedSettings;
			}
		}
	}
	else
	{
		// Branding properties from remote location - TOOD: strip anything but OCClassSettingsSourceIdentifierBranding parameters
	}

	return (flatSettingsDict);
}

@end

OCClassSettingsSourceIdentifier OCClassSettingsSourceIdentifierBranding = @"branding";
