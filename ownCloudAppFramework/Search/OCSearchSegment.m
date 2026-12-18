//
//  OCSearchSegment.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 22.08.22.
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

#import "OCSearchSegment.h"
#import <ownCloudSDK/ownCloudSDK.h>

@implementation OCSearchSegment

#pragma mark - Description
- (NSString *)description
{
	return ([NSString stringWithFormat:@"<%@: %p%@%@ hasCursor: %d, cursorOffset: %ld, range: %@>", NSStringFromClass(self.class), self,
		OCExpandVar(originalString),
		OCExpandVar(segmentedString),
		_hasCursor,
		_cursorOffset,
		NSStringFromRange(_range)
	]);
}

@end
