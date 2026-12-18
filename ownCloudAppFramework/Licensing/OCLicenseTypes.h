//
//  OCLicenseTypes.h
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

typedef NSString* OCLicenseProductIdentifier NS_TYPED_ENUM;
typedef NSString* OCLicenseFeatureIdentifier NS_TYPED_ENUM;
typedef NSString* OCLicenseProviderIdentifier NS_TYPED_ENUM;
typedef NSString* OCLicenseEnvironmentIdentifier;
typedef NSString* OCLicenseEntitlementIdentifier;
typedef NSString* OCLicenseOfferIdentifier;
typedef NSString* OCLicenseOfferGroupIdentifier;

typedef NSString* OCLicenseOfferCommitOption NS_TYPED_ENUM;
typedef NSDictionary<OCLicenseOfferCommitOption,id>* OCLicenseOfferCommitOptions;

typedef NSString* OCLicenseEntitlementEnvironmentApplicableRule;

typedef NS_ENUM(NSUInteger, OCLicenseType)
{
	OCLicenseTypeNone,		//!< NO license
	OCLicenseTypeTrial,		//!< Trial
	OCLicenseTypeSubscription,	//!< Subscription
	OCLicenseTypePurchase		//!< Regular purchase
} __attribute__((enum_extensibility(closed)));

typedef NS_ENUM(NSUInteger, OCLicenseAuthorizationStatus)
{
	OCLicenseAuthorizationStatusUnknown,		//!< Status unknown
	OCLicenseAuthorizationStatusDenied,		//!< Authorization denied
	OCLicenseAuthorizationStatusExpired,		//!< Authorization expired, existed at some point in the past
	OCLicenseAuthorizationStatusGranted		//!< Authorization granted
} __attribute__((enum_extensibility(closed)));

@class OCLicenseEnvironment;
@class OCLicenseObserver;
@class OCLicenseOffer;

NS_ASSUME_NONNULL_BEGIN

typedef void(^OCLicenseObserverAuthorizationStatusUpdateHandler)(OCLicenseObserver * _Nonnull observer, BOOL isInitial, OCLicenseAuthorizationStatus authorizationStatus);
typedef void(^OCLicenseObserverOffersUpdateHandler)(OCLicenseObserver * _Nonnull observer, BOOL isInitial, NSArray<OCLicenseOffer *> *offers);

NS_ASSUME_NONNULL_END
