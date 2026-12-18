//
//  FileProviderEnumeratorObserver.m
//  ownCloud File Provider
//
//  Created by Felix Schwarz on 18.07.18.
//  Copyright © 2018 ownCloud GmbH. All rights reserved.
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

#import "FileProviderEnumeratorObserver.h"

@implementation FileProviderEnumeratorObserver

- (void)dealloc
{
	if (_enumerationCompletionHandler != nil)
	{
		OCLogWarning(@"Enumeration completion handler not called for FileProviderEnumeratorObserver at the time of deallocation - this should not happen");
	}
	[self completeEnumeration];
}

- (void)completeEnumeration
{
	dispatch_block_t enumerationCompletionHandler;

	@synchronized(self)
	{
		enumerationCompletionHandler = _enumerationCompletionHandler;
		_enumerationCompletionHandler = nil;
	}

	if (enumerationCompletionHandler != nil)
	{
		enumerationCompletionHandler();
	}
}

@end
