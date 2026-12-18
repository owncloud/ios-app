//
//  OCLicenseFeature.h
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
@class OCLicenseProduct;
@class OCLicenseEntitlement;

NS_ASSUME_NONNULL_BEGIN

@interface OCLicenseFeature : NSObject

@property(nullable,weak) OCLicenseManager *manager;

#pragma mark - Metadata
@property(strong,readonly) OCLicenseFeatureIdentifier identifier; //!< Identifier uniquely identifying a feature

@property(nullable,strong,readonly) NSString *localizedName; //!< Localized name of the feature
@property(nullable,strong,readonly) NSString *localizedDescription; //!< Localized description of the feature

#pragma mark - Ownership
@property(strong) NSHashTable<OCLicenseProduct *> *containedInProducts; //!< Products in which this feature is contained
@property(nullable,strong,nonatomic) NSArray<OCLicenseEntitlement *> *entitlements; //!< Array of entitlements relevant to this feature

+ (instancetype)featureWithIdentifier:(OCLicenseFeatureIdentifier)identifier;
+ (instancetype)featureWithIdentifier:(OCLicenseFeatureIdentifier)identifier name:(nullable NSString *)localizedName description:(nullable NSString *)localizedDescription;

@end

NS_ASSUME_NONNULL_END
