//
//  UIImage+ViewProvider.m
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 19.04.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

#import "UIImage+ViewProvider.h"
#import "OCCircularImageView.h"

@implementation UIImage (ViewProvider)

#pragma mark - View provider
- (void)provideViewForSize:(CGSize)size inContext:(OCViewProviderContext *)context completion:(void (^)(UIView * _Nullable))completionHandler
{
	if (((NSNumber *) context.attributes[OCViewProviderContextKeyUseCircular]).boolValue)
	{
		OCCircularImageView *avatarView = nil;

		avatarView = [[OCCircularImageView alloc] initWithImage:self];
		avatarView.translatesAutoresizingMaskIntoConstraints = NO;

		completionHandler(avatarView);
	}
	else
	{
		UIImageView *imageView = [[UIImageView alloc] initWithImage:self];

		imageView.translatesAutoresizingMaskIntoConstraints = NO;

		// Apply content mode
		NSNumber *contentMode;
		if ((contentMode = context.attributes[OCViewProviderContextKeyContentMode]) != nil)
		{
			imageView.contentMode = contentMode.integerValue;
			imageView.clipsToBounds = true;
		}
		else
		{
			imageView.contentMode = UIViewContentModeScaleAspectFit;
		}

		completionHandler(imageView);
	}
}

@end
