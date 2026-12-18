//
//  OCSearchSegment.h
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

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface OCSearchSegment : NSObject

@property(assign) NSRange range; //!< The range of the segment within the search term it was extracted from.
@property(assign) BOOL hasCursor; //!< YES if the cursor is currently placed at the end or inside this segment.

@property(strong) NSString *originalString; //!< Original segment string, before normalization.
@property(assign) NSInteger cursorOffset; //!< If .hasCursor is YES, the position of the cursor within the originalString. -1 otherwise.

@property(strong) NSString *segmentedString; //!< The normalized string of this segment.

@end

NS_ASSUME_NONNULL_END
