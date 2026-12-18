//
//  OCVault+SidebarItems.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 28.02.24.
//  Copyright © 2024 ownCloud GmbH. All rights reserved.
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

#import <ownCloudSDK/ownCloudSDK.h>
#import "OCSidebarItem.h"

NS_ASSUME_NONNULL_BEGIN

@interface OCVault (SidebarItems)

@property(readonly,strong,nullable) NSArray<OCSidebarItem *> *sidebarItems;

- (void)addSidebarItem:(OCSidebarItem *)sidebarItem;
- (void)updateSidebarItem:(OCSidebarItem *)sidebarItem;
- (void)deleteSidebarItem:(OCSidebarItem *)sidebarItem;

- (void)addSidebarItemObserver:(id)owner withInitial:(BOOL)initial updateHandler:(void(^)(id owner, NSArray<OCSidebarItem *> * _Nullable sidebarItems, BOOL initial))updateHandler;

@end

extern OCKeyValueStoreKey OCKeyValueStoreKeySidebarItems;

NS_ASSUME_NONNULL_END
