//
//  OCLicenseProvider.h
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

@class OCLicenseManager;
@class OCLicenseOffer;
@class OCLicenseEntitlement;
@class OCLicenseProvider;
@class OCLicenseTransaction;

NS_ASSUME_NONNULL_BEGIN

typedef void(^OCLicenseProviderCompletionHandler)(OCLicenseProvider *provider, NSError * _Nullable error);

@interface OCLicenseProvider : NSObject

@property(weak,nullable) OCLicenseManager *manager;

- (instancetype)initWithIdentifier:(OCLicenseProviderIdentifier)identifier;

#pragma mark - Metadata
@property(strong) OCLicenseProviderIdentifier identifier; //!< Identifier uniquely identifying this license provider
@property(strong,nullable) NSString *localizedName; //!< (optional) localized name of the license provider

#pragma mark - Storage
@property(strong,nonatomic,nullable) NSURL *storageURL; //!< If .manager is not nil, URL pointing to a filesystem location where the provider can persist/cache its data.
@property(strong,nonatomic,nullable) NSData *storedData; //!< Convenience wrapper that loads/saves data from/to .storageURL

#pragma mark - Payload
@property(strong,nonatomic,nullable) NSArray <OCLicenseOffer *> *offers; //!< Offers made available by the provider. Updates to this property trigger updates in OCLicenseManager.
@property(strong,nonatomic,nullable) NSArray <OCLicenseEntitlement *> *entitlements; //!< Entitlements found by the provider. Updates to this property trigger updates in OCLicenseManager.

#pragma mark - Transaction access
- (void)retrieveTransactionsWithCompletionHandler:(void(^)(NSError * _Nullable error, NSArray <OCLicenseTransaction *> * _Nullable transactions))completionHandler; //!< Retrieve transactions

#pragma mark - IAP Messages
- (nullable NSString *)inAppPurchaseMessageForFeature:(nullable OCLicenseFeatureIdentifier)featureIdentifier; //!< (optional) Message to be shown above IAPs for the identified feature. (consolidated)

#pragma mark - Control
- (void)startProvidingWithCompletionHandler:(OCLicenseProviderCompletionHandler)completionHandler; //!< Called when the provider should start providing payloads
- (void)stopProvidingWithCompletionHandler:(OCLicenseProviderCompletionHandler)completionHandler; //!< Called when the provider should stop providing payloads

@end

extern NSNotificationName OCLicenseProviderInAppPurchaseMessageChangedNotification; //!< Notification to be sent when the in-app purchase message should be re-requested

NS_ASSUME_NONNULL_END
