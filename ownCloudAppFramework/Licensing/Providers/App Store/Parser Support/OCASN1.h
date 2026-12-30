//
//  OCASN1.h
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

NS_ASSUME_NONNULL_BEGIN

@interface OCASN1 : NSObject

@property(nullable,assign) void *data;
@property(assign) NSUInteger length;

@property(strong,nonatomic,readonly,nullable) NSString *UTF8String;
@property(strong,nonatomic,readonly,nullable) NSDate *RFC3339Date;
@property(strong,nonatomic,readonly,nullable) NSNumber *integer;

@property(strong,nullable) NSMutableArray *containers;

- (instancetype)initWithData:(void *)data length:(size_t)length;

- (OCLicenseAppStoreReceiptParseError)parseSetsOfSequencesWithContainerProvider:(nullable id(^)(void))containerProvider interpreter:(OCLicenseAppStoreReceiptParseError(^)(id container, OCLicenseAppStoreReceiptFieldType, OCASN1 *contents))interpreter;

@end

NS_ASSUME_NONNULL_END

#endif /* DISABLE_APPSTORE_LICENSING */
