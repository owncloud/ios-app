//
//  OCCore+FPServices.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 22.07.20.
//  Copyright © 2020 ownCloud GmbH. All rights reserved.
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
#import "OCCore+FPServices.h"
#import "OCBookmark+FPServices.h"
#import "OCVault+FPServices.h"
#import "OCFileProviderService.h"
#import "OCFileProviderServiceSession.h"

#import <objc/runtime.h>

static NSString *sOCCoreFPServiceSessionKey = @"sOCCoreFPServiceSessionKey";

@implementation OCCore (FPServices)

- (void)acquireFileProviderServicesHostWithCompletionHandler:(void(^)(NSError * _Nullable error, id<OCFileProviderServicesHost> _Nullable, void(^ _Nullable doneHandler)(void)))completionHandler errorHandler:(void(^)(NSError *error))errorHandler
{
	OCFileProviderServiceSession *session;

	if (!OCVault.hostHasFileProvider)
	{
		OCLogError(@"Attempt to acquire file provider service host failed due to missing File Provider");
		completionHandler(OCError(OCErrorFeatureNotImplemented), nil, ^{});
		return;
	}

	@synchronized(sOCCoreFPServiceSessionKey)
	{
		if ((session = objc_getAssociatedObject(self, (__bridge void *)sOCCoreFPServiceSessionKey)) == nil)
		{
			if ((session = [[OCFileProviderServiceSession alloc] initWithServiceURL:self.vault.fpServicesURL]) != nil)
			{
				objc_setAssociatedObject(self, (__bridge void *)sOCCoreFPServiceSessionKey, session, OBJC_ASSOCIATION_RETAIN);
			}
		}
	}

	[session acquireFileProviderServicesHostWithCompletionHandler:completionHandler errorHandler:errorHandler];
}

@end
