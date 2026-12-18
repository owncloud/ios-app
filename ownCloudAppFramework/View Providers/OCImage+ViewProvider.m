//
//  OCImage+ViewProvider.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 18.01.22.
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

#import "OCImage+ViewProvider.h"
#import "OCCircularImageView.h"

#import <PocketSVG.h>

@implementation OCImage (ViewProvider)

- (void)provideViewForSize:(CGSize)size inContext:(nullable OCViewProviderContext *)context completion:(void(^)(OCView * _Nullable view))completionHandler
{
	BOOL isAvatar = [self isKindOfClass:OCAvatar.class];
	BOOL isSVGImage = [self.mimeType hasPrefix:@"image/svg"];

	if (isSVGImage && (self.data != nil))
	{
		NSString *svgString;
		NSArray<SVGBezierPath *> *svgPaths;

		if ((svgString = [[NSString alloc] initWithData:self.data encoding:NSUTF8StringEncoding]) != nil)
		{
			if ((svgPaths = [SVGBezierPath pathsFromSVGString:svgString]) != nil)
			{
				// Success
				dispatch_async(dispatch_get_main_queue(), ^{
					SVGImageView *imageView = [SVGImageView new];

					imageView.translatesAutoresizingMaskIntoConstraints = NO;
					imageView.contentMode = UIViewContentModeScaleAspectFit;
					imageView.paths = svgPaths;

					completionHandler(imageView);
				});

				return;
			}
		}

		// Failure
		completionHandler(nil);

		return;
	}

	// Fallback to regular decoding
	[self requestImageForSize:size scale:0 withCompletionHandler:^(OCImage * _Nullable ocImage, NSError * _Nullable error, CGSize maximumSizeInPoints, UIImage * _Nullable image) {
		if (image != nil)
		{
			dispatch_async(dispatch_get_main_queue(), ^{
				if (isAvatar)
				{
					OCCircularImageView *avatarView = nil;

					avatarView = [[OCCircularImageView alloc] initWithImage:image];
					avatarView.translatesAutoresizingMaskIntoConstraints = NO;

					completionHandler(avatarView);
				}
				else
				{
					UIImageView *imageView = [[UIImageView alloc] initWithImage:image];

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
			});
		}
		else
		{
			completionHandler(nil);
		}
	}];
}

@end
