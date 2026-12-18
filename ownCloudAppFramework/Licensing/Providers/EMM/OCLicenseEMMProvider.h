//
//  OCLicenseEMMProvider.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 18.05.20.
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

#import <ownCloudApp/ownCloudApp.h>

NS_ASSUME_NONNULL_BEGIN

@interface OCLicenseEMMProvider : OCLicenseProvider

@property(readonly,class,nonatomic) BOOL isEMMVersion;
@property(strong,readonly) NSArray<OCLicenseProductIdentifier> *unlockedProductIdentifiers;

- (instancetype)initWithUnlockedProductIdentifiers:(NSArray<OCLicenseProductIdentifier> *)unlockedProductIdentifiers;

@end

extern OCLicenseProviderIdentifier OCLicenseProviderIdentifierEMM;

NS_ASSUME_NONNULL_END
