//
//  LicenseRequirements.swift
//  ownCloud
//
//  Created by Felix Schwarz on 05.12.19.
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

import UIKit
import ownCloudApp

public struct LicenseRequirements {
	public var feature : OCLicenseFeatureIdentifier

	public func isUnlocked(for core: OCCore) -> Bool {
		return OCLicenseManager.shared.authorizationStatus(forFeature: self.feature, in: core.licenseEnvironment) == .granted
	}

	public init(feature: OCLicenseFeatureIdentifier) {
		self.feature = feature
	}
}
