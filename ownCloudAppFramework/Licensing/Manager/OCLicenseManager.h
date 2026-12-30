//
//  OCLicenseManager.h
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
#import <ownCloudSDK/ownCloudSDK.h>
#import "OCLicenseTypes.h"

NS_ASSUME_NONNULL_BEGIN

@class OCLicenseFeature;
@class OCLicenseProvider;
@class OCLicenseProduct;
@class OCLicenseOffer;
@class OCLicenseObserver;
@class OCLicenseTransaction;

@interface OCLicenseManager : NSObject <OCLogTagging>

@property(strong,nonatomic,class,readonly) OCLicenseManager *sharedLicenseManager;

@property(strong,nonatomic,readonly) OCAsyncSequentialQueue *queue;

// MARK: - Feature/product registration
- (void)registerFeature:(OCLicenseFeature *)feature; //!< Register a feature with the license manager
- (void)registerProduct:(OCLicenseProduct *)product; //!< Register a product with the license manager

// MARK: - Feature/product resolution
- (nullable OCLicenseProduct *)productWithIdentifier:(OCLicenseProductIdentifier)productIdentifier; //!< Returns the product for the passed identifier - or nil if none with that identifier was found.
- (nullable OCLicenseFeature *)featureWithIdentifier:(OCLicenseFeatureIdentifier)featureIdentifier; //!< Returns the feature for the passed identifier - or nil if none with that identifier was found.
- (nullable OCLicenseProduct *)productWithFeatureIdentifier:(OCLicenseFeatureIdentifier)featureIdentifier withinProductIdentifiers:(NSArray<OCLicenseProductIdentifier> *)productIdentifiers; //!< Returns the first product matching productIdentifiers and containing the feature identified by featureIdentifier

- (nullable NSArray<OCLicenseOffer *> *)offersForFeature:(OCLicenseFeature *)feature; //!< Returns an array of offers for products containing that feature, sorted by price.
- (nullable NSArray<OCLicenseOffer *> *)offersForProduct:(OCLicenseProduct *)product; //!< Returns an array of offers for the product, sorted by price.

- (nullable NSArray<OCLicenseFeature *> *)featuresWithOffers:(BOOL)withOffers; //!< Returns an array of features for which offers are available

// MARK: - Provider management
- (void)addProvider:(OCLicenseProvider *)provider; //!< Add an entitlement and offer provider to the license manager
- (void)removeProvider:(OCLicenseProvider *)provider; //!< Remove an entitlement and offer provider from the license manager
- (nullable OCLicenseProvider *)providerForIdentifier:(OCLicenseProviderIdentifier)providerIdentifier; //!< Retrieve a provider by its identifier

// MARK: - Observation
- (OCLicenseObserver *)observeProducts:(nullable NSArray<OCLicenseProductIdentifier> *)productIdentifiers features:(nullable NSArray<OCLicenseFeatureIdentifier> *)featureIdentifiers inEnvironment:(OCLicenseEnvironment *)environment withOwner:(nullable id)owner updateHandler:(OCLicenseObserverAuthorizationStatusUpdateHandler)updateHandler; //!< Starts observing the authorization status of the products and features identified by their respective identifiers, in the passed environment. The passed .updateHandler will be called whenever the authorization status changes. An owner to which only a weak reference is stored can be passed for convenience. If the owner is deallocated, the observation will stop automatically. 
- (OCLicenseObserver *)observeOffersForProducts:(nullable NSArray<OCLicenseProductIdentifier> *)productIdentifiers features:(nullable NSArray<OCLicenseFeatureIdentifier> *)featureIdentifiers withOwner:(nullable id)owner updateHandler:(OCLicenseObserverOffersUpdateHandler)updateHandler; //!< Starts observing offers covering the provided products and features. The passed .updateHandler will be called whenever the offers change. An owner to which only a weak reference is stored can be passed for convenience. If the owner is deallocated, the observation will stop automatically.

- (void)stopObserver:(OCLicenseObserver *)observer;

// MARK: - Pending refresh tracking
- (void)performAfterCurrentlyPendingRefreshes:(dispatch_block_t)block; //!< Waits until all currently pending refreshes have been performed and then calls the block. Keep in mind pending refreshes are performed on the main thread, so you may not want to do any waiting or blocking for refreshes on the main thread, to avoid deadlocks.

// MARK: - One-off status info
- (OCLicenseAuthorizationStatus)authorizationStatusForFeature:(OCLicenseFeatureIdentifier)featureIdentifier inEnvironment:(OCLicenseEnvironment *)environment;
- (OCLicenseAuthorizationStatus)authorizationStatusForProduct:(OCLicenseProductIdentifier)productIdentifier inEnvironment:(OCLicenseEnvironment *)environment;

// MARK: - IAP Messages
- (nullable NSString *)inAppPurchaseMessageForFeature:(nullable OCLicenseFeatureIdentifier)featureIdentifier; //!< (optional) Message to be shown above IAPs for the identified feature. (consolidated)

// MARK: - Transactions
- (void)retrieveAllTransactionsWithCompletionHandler:(void(^)(NSError * _Nullable error, NSArray<NSArray<OCLicenseTransaction *> *> * _Nullable transactionsByProvider))completionHandler;

@end

NS_ASSUME_NONNULL_END
