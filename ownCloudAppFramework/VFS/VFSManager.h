//
//  VFSManager.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 12.05.22.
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

#import <Foundation/Foundation.h>
#import <ownCloudSDK/ownCloudSDK.h>

NS_ASSUME_NONNULL_BEGIN

@interface VFSManager : NSObject <OCVFSCoreDelegate>

@property(readonly,nonatomic,class) VFSManager *sharedManager;

- (OCVFSCore *)vfsForBookmark:(OCBookmark *)bookmark;
- (OCVFSCore *)vfsForVault:(OCVault *)vault;

@end

NS_ASSUME_NONNULL_END
