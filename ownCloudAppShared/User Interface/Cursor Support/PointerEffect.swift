//
//  PointerEffect.swift
//  ownCloud
//
//  Created by Matthias Hühne on 26.03.20.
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

import UIKit

public enum PointerEffectStyle : Int {
	case highlight
	case hover
	case hoverScaled
}

public class PointerEffect : NSObject, UIPointerInteractionDelegate {
	public static func install(on view: UIView, effectStyle: PointerEffectStyle) {
		let effect = PointerEffect(for: view, effectStyle: effectStyle)

		objc_setAssociatedObject(view, &effect.objcAssociationHandle, effect, .OBJC_ASSOCIATION_RETAIN)
	}

	private var objcAssociationHandle = 1
	private var effectStyle : PointerEffectStyle

	init(for view: UIView, effectStyle: PointerEffectStyle) {
		self.effectStyle = effectStyle
		super.init()

		customPointerInteraction(on: view, pointerInteractionDelegate: self)
	}

	// MARK: - UIPointerInteractionDelegate
	private func customPointerInteraction(on view: UIView, pointerInteractionDelegate: UIPointerInteractionDelegate) {
		let pointerInteraction = UIPointerInteraction(delegate: pointerInteractionDelegate)
		view.addInteraction(pointerInteraction)
	}

	public func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? {
		var pointerStyle: UIPointerStyle?

		if let interactionView = interaction.view {
			let targetedPreview = UITargetedPreview(view: interactionView)

			switch effectStyle {
			case .highlight:
				pointerStyle = UIPointerStyle(effect: UIPointerEffect.highlight(targetedPreview))
			case .hover:
				pointerStyle = UIPointerStyle(effect: UIPointerEffect.hover(targetedPreview, preferredTintMode: .overlay, prefersShadow: false, prefersScaledContent: false))
			case .hoverScaled:
				pointerStyle = UIPointerStyle(effect: UIPointerEffect.hover(targetedPreview, preferredTintMode: .overlay, prefersShadow: false, prefersScaledContent: true))
			}
		}
		return pointerStyle
	}
}
