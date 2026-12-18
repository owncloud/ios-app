//
//  OCThemeValues.h
//  ownCloudAppFramework
//
//  Created by Matthias Hühne on 08.02.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

@interface OCThemeValues : NSObject

#pragma mark - Common
@property(readonly,nullable,nonatomic) NSString *logo;
@property(readonly,nullable,nonatomic) NSString *name;
@property(readonly,nullable,nonatomic) NSString *slogan;

- (instancetype)initWithURL:(NSURL *)inURL core:(OCCore *)core;
- (NSProgress *)retrieveThemeJSONWithCompletionHandler:(void(^)(NSError * _Nullable error))completionHandler;
- (void)retrieveLogoWithChangeHandler:(OCResourceRequestChangeHandler)changeHandler;

@end

NS_ASSUME_NONNULL_END
