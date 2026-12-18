//
//  OCLicenseAppStoreProvider.h
//  ownCloud
//
//  Created by Felix Schwarz on 24.11.19.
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

#import <ownCloudSDK/ownCloudSDK.h>

#import "OCLicenseProvider.h"
#import "OCLicenseAppStoreItem.h"
#import "OCLicenseAppStoreReceipt.h"
#import "OCLicenseManager.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^OCLicenseAppStoreRestorePurchasesCompletionHandler)(NSError * _Nullable error);
typedef void(^OCLicenseAppStoreRefreshProductsCompletionHandler)(NSError * _Nullable error);

typedef NS_ENUM(NSInteger, OCLicenseAppStoreProviderError)
{
	OCLicenseAppStoreProviderErrorPurchasesNotAllowed,
	OCLicenseAppStoreProviderErrorPurchasesNotAllowedForVPPCopies
};

@interface OCLicenseAppStoreProvider : OCLicenseProvider <OCLogTagging>
{
	OCLicenseAppStoreReceipt *_receipt;
}

@property(nullable,strong,readonly,nonatomic) OCLicenseAppStoreReceipt *receipt;

@property(strong,readonly,class) NSURL *appStoreManagementURL;

@property(strong) NSArray<OCLicenseAppStoreItem *> *items;

@property(nonatomic,readonly) BOOL purchasesAllowed;
@property(nonatomic,readonly) BOOL isVolumePurchase;

#pragma mark - Init
- (instancetype)initWithItems:(NSArray<OCLicenseAppStoreItem *> *)items;

#pragma mark - Refreshing products
- (void)refreshProductsWithCompletionHandler:(OCLicenseAppStoreRefreshProductsCompletionHandler)completionHandler; //!< Re-requests the list of products from the App Store
- (void)refreshProductsIfNeededWithCompletionHandler:(OCLicenseAppStoreRefreshProductsCompletionHandler)completionHandler; //!< Requests the list of products from the App Store if it hasn't already (or failed due to f.ex. a lack of connectivity)

#pragma mark - Restoring IAPs
- (void)restorePurchasesWithCompletionHandler:(OCLicenseAppStoreRestorePurchasesCompletionHandler)completionHandler; //!< Restores in-app purchases and calls the completion handler when done

@end

@interface OCLicenseManager (AppStore)

@property(readonly,nonatomic,strong,nullable,class) OCLicenseAppStoreProvider *appStoreProvider; //! Convenience accessor for the AppStore Provider 

@end

extern OCLicenseProviderIdentifier OCLicenseProviderIdentifierAppStore;

extern NSErrorDomain OCLicenseAppStoreProviderErrorDomain;

NS_ASSUME_NONNULL_END

#endif /* DISABLE_APPSTORE_LICENSING */
