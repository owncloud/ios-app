//
//  NSDate+ComputedTimes.h
//  ownCloud
//
//  Created by Felix Schwarz on 19.03.21.
//  Copyright © 2021 ownCloud GmbH. All rights reserved.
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

NS_ASSUME_NONNULL_BEGIN

@interface NSDate (ComputedTimes)

+ (instancetype)startOfRelativeDay:(NSInteger)dayOffset;
+ (instancetype)startOfRelativeWeek:(NSInteger)weekOffset;
+ (instancetype)startOfRelativeMonth:(NSInteger)monthOffset;
+ (instancetype)startOfRelativeYear:(NSInteger)yearOffset;

+ (nullable instancetype)dateFromKeywordString:(NSString *)dateString;

@end

NS_ASSUME_NONNULL_END
