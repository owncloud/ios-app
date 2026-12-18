//
//  OCLicenseAppStoreItem.h
//  ownCloud
//
//  Created by Felix Schwarz on 25.11.19.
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

#ifndef DISABLE_APPSTORE_LICENSING

#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>
#import "OCLicenseOffer.h"
#import "OCLicenseDuration.h"

NS_ASSUME_NONNULL_BEGIN

typedef NSString* OCLicenseAppStoreProductIdentifier;

@interface OCLicenseAppStoreItem : NSObject

@property(strong,readonly) OCLicenseAppStoreProductIdentifier identifier;

@property(assign,readonly) OCLicenseType type;

@property(nullable,strong,readonly) OCLicenseDuration *trialDuration;

@property(strong,readonly) OCLicenseProductIdentifier productIdentifier;

@property(nullable,strong) SKProduct *storeProduct;
@property(nullable,strong) OCLicenseOffer *offer;

+ (instancetype)trialWithAppStoreIdentifier:(OCLicenseAppStoreProductIdentifier)identifier trialDuration:(OCLicenseDuration *)trialDuration productIdentifier:(OCLicenseProductIdentifier)productIdentifier;

+ (instancetype)nonConsumableIAPWithAppStoreIdentifier:(OCLicenseAppStoreProductIdentifier)identifier productIdentifier:(OCLicenseProductIdentifier)productIdentifier;

+ (instancetype)subscriptionWithAppStoreIdentifier:(OCLicenseAppStoreProductIdentifier)identifier productIdentifier:(OCLicenseProductIdentifier)productIdentifier trialDuration:(OCLicenseDuration *)trialDuration;

@end

NS_ASSUME_NONNULL_END

#endif /* DISABLE_APPSTORE_LICENSING */
