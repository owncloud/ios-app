//
//  OCLicenseTransaction.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 05.12.19.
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

NS_ASSUME_NONNULL_BEGIN

@class OCLicenseProvider;
@class OCLicenseProduct;

typedef NSString* OCLicenseTransactionIdentifier;

@interface OCLicenseTransaction : NSObject

@property(nullable,weak) OCLicenseProvider *provider;

@property(nullable,strong) OCLicenseTransactionIdentifier identifier; //!< Transaction ID

@property(assign) OCLicenseType type; //!< Type

@property(assign) NSInteger quantity; //!< Quantity
@property(nullable,strong) NSString *name; //!< Name of item (typically product name)

@property(nullable,strong) OCLicenseProductIdentifier productIdentifier;
@property(nullable,strong,nonatomic,readonly) OCLicenseProduct *product;

@property(nullable,strong) NSDate *date;
@property(nullable,strong) NSDate *endDate;
@property(nullable,strong) NSDate *cancellationDate;

@property(nullable,strong,nonatomic) NSArray<NSDictionary<NSString *, id> *> *tableRows;
@property(nullable,strong,nonatomic) NSArray<NSDictionary<NSString *, NSString *> *> *displayTableRows;

@property(nullable,strong) NSDictionary<NSString *, NSURL *> *links;

+ (instancetype)transactionWithProvider:(nullable OCLicenseProvider *)provider identifier:(OCLicenseTransactionIdentifier)identifier type:(OCLicenseType)type quantity:(NSInteger)quantity name:(NSString *)name productIdentifier:(nullable OCLicenseProductIdentifier)productIdentifier date:(nullable NSDate *)date endDate:(nullable NSDate *)endDate cancellationDate:(nullable NSDate *)cancellationDate;

+ (instancetype)transactionWithProvider:(nullable OCLicenseProvider *)provider tableRows:(NSArray<NSDictionary<NSString *, id> *> *)tableRows;

@end

NS_ASSUME_NONNULL_END
