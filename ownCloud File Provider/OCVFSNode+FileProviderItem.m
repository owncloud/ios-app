//
//  OCVFSNode+FileProviderItem.m
//  ownCloud File Provider
//
//  Created by Felix Schwarz on 04.05.22.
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

#import "OCVFSNode+FileProviderItem.h"
#import "OCItem+FileProviderItem.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#if OC_FEATURE_AVAILABLE_FILEPROVIDER

@implementation OCVFSNode (FileProviderItem)

- (NSString *)filename
{
	return (self.name);
}

- (NSFileProviderItemIdentifier)itemIdentifier
{
	OCVFSItemID vfsItemID = self.vfsItemID;

	if ([vfsItemID isEqual:OCVFSItemIDRoot])
	{
		return (NSFileProviderRootContainerItemIdentifier);
	}

	return (vfsItemID);
}

- (NSFileProviderItemIdentifier)parentItemIdentifier
{
	OCVFSItemID vfsParentItemID = self.vfsParentItemID;

	if ([vfsParentItemID isEqual:OCVFSItemIDRoot])
	{
		return (NSFileProviderRootContainerItemIdentifier);
	}

	return (vfsParentItemID);
}

- (UTType *)contentType
{
	return (UTTypeFolder);
}

- (NSFileProviderItemCapabilities)capabilities
{
	if (self.location != nil)
	{
		// Return capabilities of item at .location
		OCItem *locationItem;

		if ((locationItem = self.locationItem) != nil)
		{
			NSFileProviderItemCapabilities capabilities = locationItem.capabilities;

			if (locationItem.path.isRootPath)
			{
				// Disallow renaming, moving or deletion of root folders
				capabilities &= ~(NSFileProviderItemCapabilitiesAllowsReparenting|NSFileProviderItemCapabilitiesAllowsRenaming|NSFileProviderItemCapabilitiesAllowsDeleting);
			}

			return (capabilities);
		}
	}

	return (NSFileProviderItemCapabilitiesAllowsContentEnumerating);
}

- (NSNumber *)documentSize
{
	return (nil); // Despite being documented as optional, this method is invoked when copying a space from one account to another space of another account via drag and drop
}

@end

#endif /* OC_FEATURE_AVAILABLE_FILEPROVIDER */
