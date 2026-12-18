//
//  NSObject+AnnotatedProperties.h
//  ownCloud
//
//  Created by Felix Schwarz on 09.09.19.
//  Copyright © 2019 ownCloud GmbH. All rights reserved.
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

@interface NSObject (AnnotatedProperties)

- (id)valueForAnnotatedProperty:(NSString *)annotatedPropertyName withGenerator:(id(^)(void))generator;

- (nullable id)valueForAnnotatedProperty:(NSString *)annotatedPropertyName;
- (void)setValue:(nullable id)value forAnnotatedProperty:(NSString *)annotatedPropertyName;

@end

NS_ASSUME_NONNULL_END
