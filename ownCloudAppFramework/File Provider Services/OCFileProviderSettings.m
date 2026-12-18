//
//  OCFileProviderSettings.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 25.09.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

#import "OCFileProviderSettings.h"

@implementation OCFileProviderSettings

+ (OCClassSettingsIdentifier)classSettingsIdentifier
{
	return (OCClassSettingsIdentifierFileProvider);
}

+ (nullable NSDictionary<OCClassSettingsKey,id> *)defaultSettingsForIdentifier:(nonnull OCClassSettingsIdentifier)identifier {
	return (@{
		OCClassSettingsKeyFileProviderBrowseable : @(YES)
	});
}

+ (OCClassSettingsMetadataCollection)classSettingsMetadata
{
	return (@{
		// FileProvider
		OCClassSettingsKeyFileProviderBrowseable : @{
			OCClassSettingsMetadataKeyType 		: OCClassSettingsMetadataTypeBoolean,
			OCClassSettingsMetadataKeyDescription 	: @"Controls whether the account content is available to other apps via File Provider / Files.app.",
			OCClassSettingsMetadataKeyStatus	: OCClassSettingsKeyStatusSupported,
			OCClassSettingsMetadataKeyCategory	: @"FileProvider",
		}
	});
}

+ (BOOL)browseable
{
	return ([([self classSettingForOCClassSettingsKey:OCClassSettingsKeyFileProviderBrowseable]) boolValue]);
}

@end

OCClassSettingsIdentifier OCClassSettingsIdentifierFileProvider = @"fileprovider";
OCClassSettingsKey OCClassSettingsKeyFileProviderBrowseable = @"browseable";
