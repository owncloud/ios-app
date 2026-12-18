//
//  OCThemeValues.m
//  ownCloudAppFramework
//
//  Created by Matthias Hühne on 08.02.23.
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

#import "OCThemeValues.h"

@interface OCThemeValues()
{
	NSDictionary<NSString *, id> *_common;
	NSDictionary<NSString *, id> *_ios;
}

@property(readonly,strong) NSDictionary<NSString *, id> *rawJSON;
@property(weak) OCCore *core;
@property(nonatomic, retain) NSURL *url;

@end

@implementation OCThemeValues

#pragma mark - Common
@dynamic logo;
@dynamic name;
@dynamic slogan;

- (instancetype)initWithURL:(NSURL *)inURL core:(OCCore *)core
{
	if ((self = [super init]) != nil)
	{
		_url = inURL;
		_core = core;
	}

	return (self);
}

#pragma mark - Retrieve theme values
- (NSProgress *)retrieveThemeJSONWithCompletionHandler:(void(^)(NSError * _Nullable error))completionHandler
{
	OCHTTPRequest *request;
	NSProgress *progress = nil;

	if ((request = [OCHTTPRequest requestWithURL:self.url]) != nil)
	{
		progress = [self.core.connection sendRequest:request ephermalCompletionHandler:^(OCHTTPRequest *request, OCHTTPResponse *response, NSError *error) {
			NSData *responseBody = response.bodyData;

			if ((error == nil) && response.status.isSuccess && (responseBody!=nil))
			{
				NSDictionary<NSString *, id> *rawJSON;

				if ((rawJSON = [NSJSONSerialization JSONObjectWithData:responseBody options:0 error:&error]) != nil)
				{
					if ((rawJSON = OCTypedCast(rawJSON, NSDictionary)) != nil)
					{
						self->_rawJSON = rawJSON;
						self->_common = rawJSON[@"common"];
						self->_ios = rawJSON[@"ios"];
					}
					else
					{
						error = OCError(OCErrorResponseUnknownFormat);
					}
				}
			}
			else
			{
				if (error == nil)
				{
					error = response.status.error;
				}
			}
			completionHandler(error);
		}];
	}

	return (progress);
}

- (void)retrieveLogoWithChangeHandler:(OCResourceRequestChangeHandler)changeHandler
{
	OCResourceRequest *iconResourceRequest = [OCResourceRequestURLItem requestURLItem:[_core.connection.bookmark.url URLByAppendingPathComponent: self.logo] identifier:nil version:OCResourceRequestURLItem.daySpecificVersion structureDescription:@"icon" waitForConnectivity:YES changeHandler:changeHandler];
	iconResourceRequest.lifetime = OCResourceRequestLifetimeSingleRun;
	iconResourceRequest.retryIfNotFound = NO;

	OCResourceManager *resourceManager = self.core.vault.resourceManager;
	[resourceManager startRequest:iconResourceRequest];
}

#pragma mark - Common
- (NSString *)logo
{
	return (OCTypedCast(_rawJSON[@"common"][@"logo"], NSString));
}

- (NSString *)name
{
	return (OCTypedCast(_rawJSON[@"common"][@"name"], NSString));
}

- (NSString *)slogan
{
	return (OCTypedCast(_rawJSON[@"common"][@"slogan"], NSString));
}

@end

