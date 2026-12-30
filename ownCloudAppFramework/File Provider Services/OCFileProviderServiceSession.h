//
//  OCFileProviderServiceSession.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 06.08.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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
#import "OCFileProviderService.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^OCFileProviderServiceSessionErrorHandler)(NSError *error);

@interface OCFileProviderServiceSession : NSObject

@property(readonly) NSURL *serviceURL;
@property(nullable,strong) OCVault *vault;

- (instancetype)initWithServiceURL:(NSURL *)serviceURL;
- (instancetype)initWithBookmark:(OCBookmark *)bookmark;
- (instancetype)initWithVault:(OCVault *)vault;

- (void)acquireFileProviderServicesHostWithCompletionHandler:(void(^)(NSError * _Nullable error, id<OCFileProviderServicesHost> _Nullable, void(^ _Nullable doneHandler)(void)))completionHandler errorHandler:(OCFileProviderServiceSessionErrorHandler)errorHandler;

- (void)incrementSessionUsage;
- (void)decrementSessionUsage;

@end

NS_ASSUME_NONNULL_END
