//
//  OCCore+LicenseEnvironment.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 05.12.19.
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

#import "OCCore+LicenseEnvironment.h"

@implementation OCCore (LicenseEnvironment)

- (OCLicenseEnvironment *)licenseEnvironment
{
	OCLicenseEnvironment *environment = nil;

	environment = [OCLicenseEnvironment environmentWithIdentifier:nil hostname:self.bookmark.url.host certificate:self.bookmark.primaryCertificate attributes:nil];
	environment.bookmarkUUID = self.bookmark.uuid;
	environment.core = self;

	return (environment);
}

@end
