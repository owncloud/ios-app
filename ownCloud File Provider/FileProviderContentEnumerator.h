//
//  FileProviderContentEnumerator.h
//  ownCloud File Provider
//
//  Created by Felix Schwarz on 05.05.22.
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
#import "FileProviderEnumeratorObserver.h"

NS_ASSUME_NONNULL_BEGIN

@interface FileProviderContentEnumerator : NSObject <NSFileProviderEnumerator, OCQueryDelegate>
{
	NSMutableArray <FileProviderEnumeratorObserver *> *_enumerationObservers;
	NSMutableArray <FileProviderEnumeratorObserver *> *_changeObservers;

	NSHashTable<OCQuery *> *_didReturnAnyContentQueries;
}

@property(nonatomic,readonly,class) OCAsyncSequentialQueue *queue;

@property(strong) OCVFSCore *vfsCore;
@property(strong) OCVFSItemID containerItemIdentifier;

@property(strong,nullable,nonatomic) OCVFSContent *content;

- (instancetype)initWithVFSCore:(OCVFSCore *)vfsCore containerItemIdentifier:(OCVFSItemID)containerItemIdentifier;

@end

NS_ASSUME_NONNULL_END
