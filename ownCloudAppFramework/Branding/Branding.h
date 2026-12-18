//
//  Branding.h
//  ownCloud
//
//  Created by Felix Schwarz on 21.01.21.
//  Copyright © 2021 ownCloud GmbH. All rights reserved.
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

NS_ASSUME_NONNULL_BEGIN

typedef NSString* BrandingLegacyKeyPath;
typedef NSString* BrandingLegacyKey;
typedef OCClassSettingsKey BrandingKey NS_TYPED_EXTENSIBLE_ENUM;
typedef NSString* BrandingFileImportMethod NS_TYPED_EXTENSIBLE_ENUM;
typedef NSString* BrandingImageName NS_TYPED_EXTENSIBLE_ENUM;
typedef NSString* BrandingAssetSuffix NS_TYPED_EXTENSIBLE_ENUM;

@protocol BrandingInitialization <NSObject>
+ (void)initializeBranding;
- (void)initializeSharedBranding;
@end

@protocol StaticProfileBridge <NSObject>
+ (void)initializeStaticProfileBridge;
+ (nullable NSDictionary<NSString *, id> *)composeBrandingDict;
@end

@interface Branding : NSObject <OCClassSettingsSupport>

@property(strong,nonatomic,readonly,class) Branding *sharedBranding;
@property(assign,nonatomic) BOOL allowBranding; //!< YES if branding is allowed. If NO, computedValueForClassSettingsKey returns only default values.
@property(assign,nonatomic) BOOL allowThemeSelection; //!< YES if theme selection is allowed

@property(strong,nullable,nonatomic,readonly) NSBundle *appBundle; //!< Bundle of the main app

- (NSArray<NSString *> *)appURLSchemesForBundleURLName:(nullable NSString *)bundleURLName; //!< URL schemes from the app's Info.plist matching the provided CFBundleURLName.

@property(strong) NSDictionary<OCClassSettingsKey, BrandingLegacyKeyPath> *legacyKeyPathsByClassSettingsKeys;
- (void)registerLegacyKeyPath:(BrandingLegacyKeyPath)keyPath forClassSettingsKey:(OCClassSettingsKey)classSettingsKey;

@property(strong,nullable,nonatomic,readonly) NSDictionary<BrandingLegacyKey, id> *brandingProperties;
@property(assign,nonatomic,readonly) BOOL brandingPropertiesFromLocalFile;

@property(strong,nullable,nonatomic,readonly) NSString *appName; //!< Custom app name
@property(strong,nonatomic,readonly) NSString *appDisplayName; //!< Branded app name, drawing from .appName, .organizationName and OCAppIdentity, with "ownCloud" as fallback
@property(strong,nullable,nonatomic,readonly) NSString *organizationName; //!< Custom organization name
@property(strong,nullable,nonatomic,readonly) NSArray<BrandingFileImportMethod> *disabledImportMethods; //!< Disabled file import methods

- (BOOL)isImportMethodAllowed:(BrandingFileImportMethod)importMethod;

- (nullable UIImage *)brandedImageNamed:(BrandingImageName)imageName; //!< Returns the respective image from the appBundle
- (nullable UIImage *)brandedImageNamed:(BrandingImageName)imageName assetSuffix:(nullable BrandingAssetSuffix)assetSuffix; //!< Returns the respective image from the appBundle, trying to retrieve a more specific asset with the provided suffix (if provided)

- (nullable id)computedValueForClassSettingsKey:(OCClassSettingsKey)classSettingsKey;
- (nullable NSURL *)urlForClassSettingsKey:(OCClassSettingsKey)settingsKey;

- (void)registerUserDefaultsDefaults;

@end

extern OCClassSettingsIdentifier OCClassSettingsIdentifierBranding;

extern BrandingKey BrandingKeyAppName;
extern BrandingKey BrandingKeyOrganizationName;
extern BrandingKey BrandingKeyDisabledImportMethods;
extern BrandingKey BrandingKeyUserDefaultsDefaultValues;

extern BrandingFileImportMethod BrandingFileImportMethodOpenWith;
extern BrandingFileImportMethod BrandingFileImportMethodShareExtension;
extern BrandingFileImportMethod BrandingFileImportMethodFileProvider;

NS_ASSUME_NONNULL_END


