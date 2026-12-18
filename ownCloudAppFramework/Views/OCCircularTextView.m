//
//  OCCircularTextView.m
//  ownCloudApp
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

#import "OCCircularTextView.h"

@interface OCCircularTextView ()
{
	CGSize _textSize;
}
@end

@implementation OCCircularTextView

- (void)setText:(NSString *)text
{
	_text = text;
	[self setNeedsDisplay];
}

- (UIFont *)fontForSize:(CGSize)size
{
	return ([UIFont systemFontOfSize:(size.height / 2.0) weight:UIFontWeightSemibold]);
}

- (CGSize)circularContentSizeForSize:(CGSize)size
{
	CGRect boundingRect = [self.text boundingRectWithSize:size options:0 attributes:@{
		NSFontAttributeName : [self fontForSize:size],
	} context:nil];

	_textSize = CGRectStandardize(boundingRect).size;

	return (_textSize);
}

- (void)drawContentInRect:(CGRect)rect circularSize:(CGSize)size
{
	CGRect viewBounds = self.bounds;

	[[UIColor grayColor] setFill];
	UIRectFill(rect);

	[self.text drawAtPoint:CGPointMake((viewBounds.size.width - _textSize.width) / 2.0, (viewBounds.size.height - _textSize.height) / 2.0) withAttributes:@{
		NSFontAttributeName : [self fontForSize:size],
		NSForegroundColorAttributeName : UIColor.whiteColor
	}];
}

@end
