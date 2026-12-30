//
//  OCFileProviderServiceStandby.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 17.12.20.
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

#import "OCFileProviderServiceStandby.h"
#import "OCFileProviderServiceSession.h"

@interface OCFileProviderServiceStandby ()
{
	OCFileProviderServiceSession *_session;
	__weak id<OCFileProviderServicesHost> _host;
	BOOL _sessionUsageIncremented;
}
@end

@implementation OCFileProviderServiceStandby

- (instancetype)initWithCore:(OCCore *)core
{
	if ((self = [super init]) != nil)
	{
		if (OCVault.hostHasFileProvider)
		{
			_session = [[OCFileProviderServiceSession alloc] initWithBookmark:core.bookmark];

			[NSNotificationCenter.defaultCenter addObserver:self selector:@selector(_appStateChange:) name:UIApplicationDidBecomeActiveNotification object:nil];
		}
	}

	return (self);
}

- (void)start
{
	[_session acquireFileProviderServicesHostWithCompletionHandler:^(NSError * _Nullable error, id<OCFileProviderServicesHost> _Nullable host, void (^ _Nullable doneHandler)(void)) {
		OCLogDebug(@"Acquired file provider service with host=%@, error=%@", host, error);

		// Keep session open
		if (error == nil)
		{
			[self->_session incrementSessionUsage];
			self->_host = host;
			self->_sessionUsageIncremented = YES;
		}

		// Trigger sync record processing
		[host processSyncRecordsIfNeeded];

		if (doneHandler != nil)
		{
			doneHandler();
		}
	} errorHandler:^(NSError * _Nonnull error) {
		OCLogDebug(@"Error acquiring file provider service: %@", error);
	}];
}

- (void)stop
{
	_host = nil;

	if (_sessionUsageIncremented)
	{
		_sessionUsageIncremented = NO;

		OCLogDebug(@"Decrementing session usage for file provider service");

		// Balance previous retainSession() call and allow session to close
		[_session decrementSessionUsage];
	}
}

- (void)_appStateChange:(NSNotification *)notification
{
	if (_host != nil)
	{
		OCLogDebug(@"Sending processSyncRecordsIfNeeded to file provider service");
		[_host processSyncRecordsIfNeeded];
	}
}

@end
