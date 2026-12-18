//
//  OCLicenseEntitlement.h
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

#import <Foundation/Foundation.h>
#import "OCLicenseTypes.h"

NS_ASSUME_NONNULL_BEGIN

@class OCLicenseProvider;
@class OCLicenseEnvironment;

@interface OCLicenseEntitlement : NSObject

+ (instancetype)entitlementWithIdentifier:(nullable OCLicenseEntitlementIdentifier)identifier forProduct:(OCLicenseProductIdentifier)productIdentifier type:(OCLicenseType)type valid:(BOOL)valid expiryDate:(nullable NSDate *)expiryDate applicability:(nullable OCLicenseEntitlementEnvironmentApplicableRule)applicability;

#pragma mark - Metadata
@property(nullable,strong) OCLicenseEntitlementIdentifier identifier; //!< (optional) identifier uniquely identifying this license entitlement
@property(weak) OCLicenseProvider *provider; //!< Provider from which this entitlement originated

#pragma mark - Product info
@property(strong) OCLicenseProductIdentifier productIdentifier; //!< Identifiers of the product targeted by this entitlement

#pragma mark - Payload
@property(assign) OCLicenseType type;

@property(nonatomic,assign) BOOL valid; //!< If the entitlement is currently valid (i.e. has not expired)
@property(nullable,strong) NSDate *expiryDate; //!< Date the entitlement expires - or nil if it doesn't expire

@property(nullable,strong,nonatomic) NSDate *nextStatusChangeDate; //!< Date the entitlement should next be checked for changes - or nil if it doesn't need to be checked

@property(nullable,strong) OCLicenseEntitlementEnvironmentApplicableRule environmentApplicableRule; //!< If provided, a rule (as string) in NSPredicate notation to check an OCLicenseEnvironment for applicability. If nil, the entitlement's applicability is not dependent on the environment.
- (BOOL)isApplicableInEnvironment:(OCLicenseEnvironment *)environment; //!< Returns YES if the entitlement is applicable in the provided environment

- (OCLicenseAuthorizationStatus)authorizationStatusInEnvironment:(OCLicenseEnvironment *)environment; //!< Computes and returns the current authorization status for the respective environment based on .valid, .expiryDate and -isApplicableInEnvironment:

@end

NS_ASSUME_NONNULL_END
