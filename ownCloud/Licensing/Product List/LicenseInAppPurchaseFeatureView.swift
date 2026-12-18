//
//  LicenseInAppPurchaseFeatureView.swift
//  ownCloud
//
//  Created by Felix Schwarz on 15.01.20.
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

#if !DISABLE_APPSTORE_LICENSING

import UIKit
import ownCloudApp
import ownCloudAppShared

class LicenseInAppPurchaseFeatureView: UIView, Themeable {
	var feature: OCLicenseFeature
	var environment: OCLicenseEnvironment
	weak var baseViewController: UIViewController?

	private var stateObservation : NSKeyValueObservation?

	init(with feature: OCLicenseFeature, in environment: OCLicenseEnvironment, baseViewController: UIViewController?) {
		self.feature = feature
		self.environment = environment
		self.baseViewController = baseViewController

		super.init(frame: .zero)
		self.translatesAutoresizingMaskIntoConstraints = false

		buildView()

		OCLicenseManager.shared.observeProducts(nil, features: [feature.identifier], in: environment, withOwner: self) { [weak self] (_, _, status) in
			guard let button = self?.purchaseButton else { return }

			switch status {
				case .unknown, .denied, .expired:
					button.setTitle(OCLocalizedString("Unlock", nil), for: .normal)
					button.isEnabled = true

				case .granted:
					button.setTitle(OCLocalizedString("Unlocked", nil), for: .normal)
					button.isEnabled = false
			}

			button.invalidateIntrinsicContentSize()
		}

		Theme.shared.register(client: self, applyImmediately: true)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	deinit {
		Theme.shared.unregister(client: self)
	}

	var titleLabel : UILabel?
	var descriptionLabel : UILabel?

	var purchaseButton : LicenseOfferButton?

	private let titleLabelSize : CGFloat = 20
	private let descriptionLabelSize : CGFloat = 17

	func buildView() {
		titleLabel = UILabel()
		descriptionLabel = UILabel()

		guard let titleLabel = titleLabel else { return }
		guard let descriptionLabel = descriptionLabel else { return }

		titleLabel.translatesAutoresizingMaskIntoConstraints = false
		descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

		titleLabel.font = UIFont.systemFont(ofSize: self.titleLabelSize, weight: .semibold)
		descriptionLabel.font = UIFont.systemFont(ofSize: self.descriptionLabelSize)

		descriptionLabel.numberOfLines = 0

		titleLabel.text = feature.localizedName ?? feature.identifier.rawValue
		descriptionLabel.text = feature.localizedDescription ?? ""

		self.addSubview(titleLabel)
		self.addSubview(descriptionLabel)

		titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
		descriptionLabel.setContentCompressionResistancePriority(.required, for: .vertical)
		self.setContentCompressionResistancePriority(.required, for: .vertical)

		var constraints = [
			titleLabel.leftAnchor.constraint(equalTo: self.leftAnchor),
			titleLabel.topAnchor.constraint(equalTo: self.topAnchor),

			descriptionLabel.leftAnchor.constraint(equalTo: self.leftAnchor),
			descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5)
		]

		purchaseButton = LicenseOfferButton(purchaseButtonWithTitle: "", target: self, action: #selector(takeOffer))
		guard let purchaseButton = purchaseButton else { return }

		self.addSubview(purchaseButton)

		constraints.append(contentsOf: [
			purchaseButton.rightAnchor.constraint(equalTo: self.rightAnchor),
			purchaseButton.topAnchor.constraint(equalTo: self.topAnchor),

			titleLabel.rightAnchor.constraint(lessThanOrEqualTo: purchaseButton.leftAnchor, constant: -10),
			descriptionLabel.rightAnchor.constraint(lessThanOrEqualTo: purchaseButton.leftAnchor, constant: -10),
			descriptionLabel.bottomAnchor.constraint(equalTo: self.bottomAnchor)
		])

		NSLayoutConstraint.activate(constraints)
	}

	func applyThemeCollection(theme: Theme, collection: ThemeCollection, event: ThemeEvent) {
		titleLabel?.applyThemeCollection(collection)
		descriptionLabel?.applyThemeCollection(collection)
	}

	@objc func takeOffer() {
		let offersViewController = LicenseOffersViewController(withFeature: feature.identifier, in: environment)

		baseViewController?.present(asCard: FrameViewController(header: offersViewController.cardHeaderView!, viewController: offersViewController), animated: true)
	}
}

#endif
