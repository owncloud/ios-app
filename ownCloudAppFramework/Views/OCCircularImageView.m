//
//  OCCircularImageView.m
//  ownCloud
//
//  Created by Felix Schwarz on 19.01.22.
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

#import "OCCircularImageView.h"

@implementation OCCircularImageView

- (instancetype)init
{
	if ((self = [super init]) != nil)
	{
		self.opaque = NO;
	}

	return (self);
}

- (instancetype)initWithImage:(nullable UIImage *)image
{
	if ((self = [self init]) != nil)
	{
		_image = image;
	}

	return (self);
}

- (void)setImage:(UIImage *)image
{
	_image = image;
	[self setNeedsDisplay];
}

- (CGSize)circularContentSizeForSize:(CGSize)size
{
	return (_image.size);
}

- (void)drawContentInRect:(CGRect)rect circularSize:(CGSize)size
{
	[_image drawInRect:rect];
}

@end
