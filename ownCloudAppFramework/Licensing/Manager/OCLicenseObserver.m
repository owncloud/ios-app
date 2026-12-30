//
//  OCLicenseObserver.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 29.10.19.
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

#import "OCLicenseObserver.h"

@interface OCLicenseObserver ()
{
	BOOL _didInitialUpdate;
}
@end

@implementation OCLicenseObserver

- (void)setAuthorizationStatus:(OCLicenseAuthorizationStatus)authorizationStatus
{
	BOOL isInitial = NO;
	OCLicenseObserverAuthorizationStatusUpdateHandler updateHandler = nil;

	@synchronized(self)
	{
		if (_authorizationStatus != authorizationStatus)
		{
			_authorizationStatus = authorizationStatus;

			if ((updateHandler = self.statusUpdateHandler) != nil)
			{
				if (!_didInitialUpdate)
				{
					isInitial = YES;
					_didInitialUpdate = YES;
				}
			}
		}
	}

	if (updateHandler != nil)
	{
		updateHandler(self, isInitial, authorizationStatus);
	}
}

- (void)setOffers:(NSArray<OCLicenseOffer *> *)offers
{
	BOOL isInitial = NO;
	OCLicenseObserverOffersUpdateHandler updateHandler = nil;

	@synchronized(self)
	{
		if (![_offers isEqual:offers])
		{
			_offers = offers;

			if ((updateHandler = self.offersUpdateHandler) != nil)
			{
				if (!_didInitialUpdate)
				{
					isInitial = YES;
					_didInitialUpdate = YES;
				}
			}
		}
	}

	if (updateHandler != nil)
	{
		updateHandler(self, isInitial, offers);
	}
}

@end
