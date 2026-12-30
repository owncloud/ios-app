//
//  NSError+MessageResolution.m
//  ownCloud File Provider
//
//  Created by Felix Schwarz on 09.04.19.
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

#import <ownCloudSDK/ownCloudSDK.h>
#import "NSError+MessageResolution.h"

@implementation NSError (MessageResolution)

- (NSError *)resolvedErrorWithTranslation:(BOOL)withTranslation
{
	if ([self.domain isEqual:OCErrorDomain])
	{
		NSErrorDomain errorDomain = self.domain;
		NSInteger errorCode = self.code;

		NSString *localizedDescription = self.localizedDescription;
		NSString *localizedFailureReason = self.localizedFailureReason;

		NSMutableDictionary *resolvedDict = [NSMutableDictionary new];

		if (localizedDescription != nil)
		{
			resolvedDict[NSLocalizedDescriptionKey] = localizedDescription;
		}

		if (localizedFailureReason != nil)
		{
			resolvedDict[NSLocalizedFailureReasonErrorKey] = localizedFailureReason;
		}

		if (withTranslation)
		{
			errorDomain = NSCocoaErrorDomain;

			resolvedDict[NSUnderlyingErrorKey] = self;

			switch ((OCError)self.code)
			{
				case OCErrorItemAlreadyExists:
					errorCode = NSFileWriteFileExistsError;
				break;

				case OCErrorItemNotFound:
				case OCErrorItemDestinationNotFound:
				case OCErrorFileNotFound:
					errorCode = NSFileNoSuchFileError;
				break;

				case OCErrorFeatureNotImplemented:
				case OCErrorItemOperationForbidden:
					errorCode = NSFeatureUnsupportedError;
				break;

				case OCErrorItemInsufficientPermissions:
					errorCode = NSFileWriteNoPermissionError;
				break;

				case OCErrorCancelled:
					errorCode = NSUserCancelledError;
				break;

				case OCErrorInsufficientStorage:
					errorCode = NSFileWriteOutOfSpaceError;
				break;

				default:
					errorCode = NSFileReadUnknownError;
				break;
			}
		}

		return ([NSError errorWithDomain:errorDomain code:errorCode userInfo:resolvedDict]);
	}

	return (self);
}

- (NSError *)translatedError
{
	return ([self resolvedErrorWithTranslation:YES]);
}

@end
