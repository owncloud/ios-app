//
//  LAContext+Extension.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 09/05/2018.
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

import LocalAuthentication
import UIKit
import ownCloudSDK

extension LAContext {
	public func supportedBiometricsAuthenticationName() -> String? {
		if  canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) {
			switch self.biometryType {
				case .faceID : return OCLocalizedString("Face ID", nil)
				case .touchID: return OCLocalizedString("Touch ID", nil)
				case .opticID: return OCLocalizedString("Optic ID", nil)
				case .none: return nil
				@unknown default: return nil
			}
		}
		return nil
	}

	public func biometricsAuthenticationImage() -> UIImage? {
		if  canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) {
			switch self.biometryType {
				case .faceID:
					return UIImage(systemName: "faceid")

				case .touchID:
					return UIImage(systemName: "touchid")

				case .opticID:
					return UIImage(systemName: "opticid")

				case .none: return nil
				@unknown default: return nil
			}
		}
		return nil
	}
}
