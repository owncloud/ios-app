//
//  OCViewHost.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 18.01.22.
//  Copyright © 2022 ownCloud GmbH. All rights reserved.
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

#import <UIKit/UIKit.h>
#import <ownCloudSDK/ownCloudSDK.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, OCViewHostContentStatus) {
	OCViewHostContentStatusNone,
	OCViewHostContentStatusFallback,
	OCViewHostContentStatusFromResource
};

@interface OCViewHost : UIView <OCResourceRequestDelegate>

@property(readonly,nonatomic) OCViewHostContentStatus contentStatus;

@property(strong,nullable,nonatomic) OCViewProviderContext *viewProviderContext;

@property(strong,nullable,nonatomic) OCResourceRequest *request;
@property(strong,nullable,nonatomic) id<OCViewProvider> activeViewProvider;

@property(strong,nullable,nonatomic) UIView *fallbackView;
@property(assign) CGSize fallbackSize;

- (instancetype)initWithFallbackSize:(CGSize)fallbackSize;
- (instancetype)initWithFallbackView:(UIView *)fallbackView viewProviderContext:(nullable OCViewProviderContext *)viewProviderContext;

- (instancetype)initWithRequest:(OCResourceRequest *)request fallbackView:(nullable UIView *)fallbackView viewProviderContext:(nullable OCViewProviderContext *)viewProviderContext;
- (instancetype)initWithViewProvider:(id<OCViewProvider>)viewProvider fallbackSize:(CGSize)fallbackSize fallbackView:(nullable UIView *)fallbackView viewProviderContext:(nullable OCViewProviderContext *)viewProviderContext;

- (void)reloadView;

@end

NS_ASSUME_NONNULL_END
