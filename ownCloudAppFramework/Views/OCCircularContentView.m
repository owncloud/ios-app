//
//  OCCircularContentView.m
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

#import "OCCircularContentView.h"

@implementation OCCircularContentView

- (instancetype)init
{
	if ((self = [super init]) != nil)
	{
		self.opaque = NO;
	}

	return (self);
}

- (void)drawRect:(CGRect)rect
{
	CGSize viewSize = self.bounds.size;
	CGFloat sideLength = (viewSize.width > viewSize.height) ? viewSize.height : viewSize.width;
	CGSize circularSize = CGSizeMake(sideLength, sideLength);
	CGSize contentSize = [self circularContentSizeForSize:circularSize], renderSize;

	CGContextRef contextRef = UIGraphicsGetCurrentContext();
	UIBezierPath *clipPath = [UIBezierPath bezierPathWithOvalInRect:CGRectMake((viewSize.width - sideLength) / 2.0, (viewSize.height - sideLength) / 2.0, sideLength, sideLength)];

	if (contentSize.width > contentSize.height)
	{
		renderSize.height = sideLength;
		renderSize.width = (contentSize.width * sideLength) / contentSize.height;
	}
	else
	{
		renderSize.width = sideLength;
		renderSize.height = (contentSize.height * sideLength) / contentSize.width;
	}

	CGContextSaveGState(contextRef);

	[clipPath addClip];
	[self drawContentInRect:CGRectMake((viewSize.width - renderSize.width) / 2.0, (viewSize.height - renderSize.height) / 2.0, renderSize.width, renderSize.height) circularSize:circularSize];

	CGContextRestoreGState(contextRef);
}

- (CGSize)circularContentSizeForSize:(CGSize)size
{
	return (CGSizeMake(0, 0));
}

- (void)drawContentInRect:(CGRect)rect circularSize:(CGSize)size
{

}

@end
