//
//  CardTransitionAnimator.swift
//  ownCloud
//
//  Created by Pablo Carrascal on 25/07/2018.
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

import UIKit

final class CardTransitionDelegate: NSObject, UIViewControllerTransitioningDelegate {
	private weak var viewControllerToPresent: UIViewController?
	var withHandle : Bool
	var dismissable : Bool

	init(viewControllerToPresent: UIViewController, presentingViewController: UIViewController, withHandle: Bool = true, dismissable : Bool = true) {
		self.withHandle = withHandle
		self.dismissable = dismissable
		self.viewControllerToPresent = viewControllerToPresent

		super.init()
	}

	func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
		return CardPresentationController(presentedViewController: presented, presenting: presenting, withHandle: withHandle, dismissable: dismissable)
	}
}
