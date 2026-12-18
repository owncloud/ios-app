//
//  OCLicenseProduct.h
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
@class OCLicenseEntitlement;
@class OCLicenseFeature;

NS_ASSUME_NONNULL_BEGIN

@interface OCLicenseProduct : NSObject

@property(weak,nullable) OCLicenseManager *manager;

#pragma mark - Metadata
@property(strong,readonly) OCLicenseProductIdentifier identifier; //!< Identifier uniquely identifying the product

@property(strong) NSString *localizedName; //!< Localized name of the product
@property(nullable,strong) NSString *localizedDescription; //!< Localized description of the product

#pragma mark - Feature set
@property(nullable,strong,readonly) NSArray<OCLicenseFeatureIdentifier> *contents; //!< Array of feature identifiers of features contained in this product
@property(nullable,strong,nonatomic) NSArray<OCLicenseFeature *> *features; //!< Array of features contained in this product

#pragma mark - Access information
@property(nullable,strong,nonatomic) NSArray<OCLicenseEntitlement *> *entitlements; //!< Array of entitlements relevant to this product

+ (instancetype)productWithIdentifier:(OCLicenseProductIdentifier)identifier name:(NSString *)localizedName description:(nullable NSString *)localizedDescription contents:(NSArray<OCLicenseFeatureIdentifier> *)contents;

#pragma mark - Tools
+ (NSString *)stringForType:(OCLicenseType)type; //!< Convenience method for debugging purposes/logging - no user-facing strings

@end

NS_ASSUME_NONNULL_END
