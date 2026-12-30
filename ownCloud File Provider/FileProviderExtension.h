//
//  FileProviderExtension.h
//  ownCloud File Provider
//
//  Created by Felix Schwarz on 07.06.18.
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

#import <FileProvider/FileProvider.h>
#import <ownCloudSDK/ownCloudSDK.h>

@interface FileProviderExtension : NSFileProviderExtension <OCCoreDelegate, OCClassSettingsSupport, OCLogTagging>
{
	__weak OCCore *_core;
	NSUInteger _coreRetainCount;
	OCBookmark *_bookmark;
}

@property(weak,nonatomic,readonly) OCCore *core;
@property(strong,nonatomic,readonly) OCBookmark *bookmark;

@end

extern OCClaimExplicitIdentifier OCClaimExplicitIdentifierFileProvider;

extern OCClassSettingsKey OCClassSettingsKeyFileProviderSkipLocalErrorChecks;

#define FPLogCmdBegin(command, format,...) \
	NSString *actionLogCmdUUID = nil; \
	NSArray *actionLogTags = nil; \
	if (OCLogger.logLevel <= OCLogLevelDebug) \
	{ \
		actionLogCmdUUID = NSUUID.UUID.UUIDString; \
		actionLogTags = @[command, @"FPAction", OCLogTagTypedID(@"CmdUUID", actionLogCmdUUID) ]; \
	 \
		[[OCLogger sharedLogger] appendLogLevel:OCLogLevelDebug   functionName:@(__PRETTY_FUNCTION__) file:@(__FILE__) line:__LINE__ tags:OCLogAddTags(self,actionLogTags) message:format, ##__VA_ARGS__]; \
	} \

#define FPLogCmd(format,...) \
	if (OCLogger.logLevel <= OCLogLevelDebug) \
	{ \
		[[OCLogger sharedLogger] appendLogLevel:OCLogLevelDebug   functionName:@(__PRETTY_FUNCTION__) file:@(__FILE__) line:__LINE__ tags:OCLogAddTags(self,actionLogTags) message:format, ##__VA_ARGS__]; \
	} \

