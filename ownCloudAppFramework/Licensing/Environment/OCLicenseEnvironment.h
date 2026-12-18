//
//  OCLicenseEnvironment.h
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

typedef NSString* OCLicenseEnvironmentAttributesKey;

@interface OCLicenseEnvironment : NSObject

@property(nullable,strong) OCLicenseEnvironmentIdentifier identifier;

@property(nullable,weak) OCCore *core;
@property(nullable,strong,nonatomic) OCBookmarkUUID bookmarkUUID;
@property(nullable,strong,nonatomic) OCBookmark *bookmark;

@property(nullable,strong) NSString *hostname;
@property(nullable,strong) OCCertificate *certificate;

@property(nullable,strong) NSDictionary<OCLicenseEnvironmentAttributesKey, id> *attributes;

+ (instancetype)environmentWithIdentifier:(nullable OCLicenseEnvironmentIdentifier)identifier hostname:(nullable NSString *)hostname certificate:(nullable OCCertificate *)certificate attributes:(nullable NSDictionary<OCLicenseEnvironmentAttributesKey, id> *)attributes;

+ (instancetype)environmentWithBookmark:(OCBookmark *)bookmark;

@end

NS_ASSUME_NONNULL_END
