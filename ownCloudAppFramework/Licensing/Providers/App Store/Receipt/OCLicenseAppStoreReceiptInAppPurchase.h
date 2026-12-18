//
//  OCLicenseAppStoreReceiptInAppPurchase.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 03.12.19.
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
#import "OCLicenseAppStoreReceipt.h"

@class OCASN1;

NS_ASSUME_NONNULL_BEGIN

@interface OCLicenseAppStoreReceiptInAppPurchase : NSObject

@property(nullable,readonly,strong) NSNumber *quantity;
@property(nullable,readonly,strong) OCLicenseAppStoreProductIdentifier productID;

@property(nullable,readonly,strong) NSDate *purchaseDate;
@property(nullable,readonly,strong) NSDate *originalPurchaseDate;

@property(nullable,readonly,strong) NSDate *cancellationDate;

@property(nullable,readonly,strong) NSDate *subscriptionExpirationDate;
@property(nullable,readonly,strong) NSNumber *subscriptionInIntroOfferPeriod;

@property(nullable,readonly,strong) OCLicenseAppStoreLineItemID webOrderLineItemID;

@property(nullable,readonly,strong) OCLicenseAppStoreTransactionID transactionID;
@property(nullable,readonly,strong) OCLicenseAppStoreTransactionID originalTransactionID;

- (OCLicenseAppStoreReceiptParseError)parseField:(OCLicenseAppStoreReceiptFieldType)fieldType withContents:(OCASN1 *)contents;

@end

NS_ASSUME_NONNULL_END

#endif /* DISABLE_APPSTORE_LICENSING */
