//
//  NSObject+AnnotatedProperties.m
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

#import "NSObject+AnnotatedProperties.h"
#import <objc/runtime.h>

static NSString *sOCAnnotatedPropertiesKey = @"AnnotatedProperties";

@implementation NSObject (AnnotatedProperties)

- (NSMutableDictionary<NSString *, id> *)_annotatedProperties
{
	NSMutableDictionary<NSString *, id> *annotatedProperties = nil;

	if ((annotatedProperties = objc_getAssociatedObject(self, (__bridge void *)sOCAnnotatedPropertiesKey)) == nil)
	{
		annotatedProperties = [NSMutableDictionary new];

		objc_setAssociatedObject(self, (__bridge void *)sOCAnnotatedPropertiesKey, annotatedProperties, OBJC_ASSOCIATION_RETAIN);
	}

	return (annotatedProperties);
}

- (nullable id)valueForAnnotatedProperty:(NSString *)customPropertyName
{
	@synchronized(self)
	{
		return ([[self _annotatedProperties] objectForKey:customPropertyName]);
	}
}

- (void)setValue:(nullable id)value forAnnotatedProperty:(NSString *)annotatedPropertyName
{
	@synchronized(self)
	{
		[self _annotatedProperties][annotatedPropertyName] = value;
	}
}

- (id)valueForAnnotatedProperty:(NSString *)annotatedPropertyName withGenerator:(id(^)(void))generator
{
	id value = nil;

	@synchronized(self)
	{
		if ((value = [self valueForAnnotatedProperty:annotatedPropertyName]) == nil)
		{
			value = generator();

			[self setValue:value forAnnotatedProperty:annotatedPropertyName];
		}
	}

	return (value);
}

@end
