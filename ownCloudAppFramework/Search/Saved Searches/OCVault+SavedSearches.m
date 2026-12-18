//
//  OCVault+SavedSearches.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 13.09.22.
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

#import "OCVault+SavedSearches.h"

@implementation OCVault (SavedSearches)

+ (void)load
{
	[OCKeyValueStore registerClasses:[NSSet setWithObjects:NSArray.class, OCSavedSearch.class, nil] forKey:OCKeyValueStoreKeySavedSearches];
}

- (NSArray<OCSavedSearch *> *)savedSearches
{
	NSMutableArray<OCSavedSearch *> *savedSearches = [self.keyValueStore readObjectForKey:OCKeyValueStoreKeySavedSearches];

	return (savedSearches);
}

- (void)addSavedSearch:(OCSavedSearch *)savedSearch
{
	[self willChangeValueForKey:@"savedSearches"];

	[self.keyValueStore updateObjectForKey:OCKeyValueStoreKeySavedSearches usingModifier:^id _Nullable(id  _Nullable existingObject, BOOL * _Nonnull outDidModify) {
		NSMutableArray<OCSavedSearch *> *savedSearches = OCTypedCast(existingObject, NSMutableArray);
		if (savedSearches == nil)
		{
			savedSearches = [NSMutableArray new];
		}

		[savedSearches addObject:savedSearch];

		*outDidModify = YES;
		return (savedSearches);
	}];

	[self didChangeValueForKey:@"savedSearches"];
}

- (void)updateSavedSearch:(OCSavedSearch *)savedSearch
{
	[self willChangeValueForKey:@"savedSearches"];

	[self.keyValueStore updateObjectForKey:OCKeyValueStoreKeySavedSearches usingModifier:^id _Nullable(id  _Nullable existingObject, BOOL * _Nonnull outDidModify) {
		NSMutableArray<OCSavedSearch *> *savedSearches = OCTypedCast(existingObject, NSMutableArray);

		if (savedSearches != nil)
		{
			NSUInteger existingOffset = [savedSearches indexOfObjectPassingTest:^BOOL(OCSavedSearch * _Nonnull existingSearch, NSUInteger idx, BOOL * _Nonnull stop) {
				return ([existingSearch.uuid isEqual:savedSearch.uuid]);
			}];

			if (existingOffset != NSNotFound)
			{
				[savedSearches replaceObjectAtIndex:existingOffset withObject:savedSearch];
				*outDidModify = YES;
			}
		}

		return (savedSearches);
	}];

	[self didChangeValueForKey:@"savedSearches"];
}

- (void)deleteSavedSearch:(OCSavedSearch *)savedSearch
{
	[self willChangeValueForKey:@"savedSearches"];

	[self.keyValueStore updateObjectForKey:OCKeyValueStoreKeySavedSearches usingModifier:^id _Nullable(id  _Nullable existingObject, BOOL * _Nonnull outDidModify) {
		NSMutableArray<OCSavedSearch *> *savedSearches = OCTypedCast(existingObject, NSMutableArray);
		NSUInteger countBefore;

		if ((savedSearches != nil) && ((countBefore = savedSearches.count) > 0))
		{
			[savedSearches removeObject:savedSearch];

			if (countBefore != savedSearches.count)
			{
				*outDidModify = YES;
			}
		}

		return (savedSearches);
	}];

	[self didChangeValueForKey:@"savedSearches"];
}

- (void)addSavedSearchesObserver:(id)owner withInitial:(BOOL)initial updateHandler:(void(^)(id owner, NSArray<OCSavedSearch *> * _Nullable savedSearches, BOOL initial))updateHandler
{
	__block BOOL isInitial = initial;

	[self.keyValueStore addObserver:^(OCKeyValueStore * _Nonnull store, id  _Nullable owner, OCKeyValueStoreKey  _Nonnull key, id  _Nullable newValue) {
		NSMutableArray<OCSavedSearch *> *savedSearches = OCTypedCast(newValue, NSMutableArray);
		BOOL isInitialCall = isInitial;
		isInitial = NO;

		dispatch_async(dispatch_get_main_queue(), ^{
			updateHandler(owner, savedSearches, isInitialCall);
		});
	} forKey:OCKeyValueStoreKeySavedSearches withOwner:owner initial:initial];
}

@end

OCKeyValueStoreKey OCKeyValueStoreKeySavedSearches = @"savedSearches";
