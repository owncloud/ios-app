//
//  ThemeCSS+AutoSelectors.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 19.03.23.
//  Copyright © 2023 ownCloud GmbH. All rights reserved.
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

extension UILabel: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.label]
	}
}

extension UICollectionReusableView: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.cell]
	}
}

extension UICollectionView: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.collection]
	}
}

extension UITableView: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		switch style {
			case .grouped: return [.grouped, .table]
			case .insetGrouped: return [.insetGrouped, .table]
			default: return [.table] // includes .plain
		}
	}
}

extension UINavigationBar: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.navigationBar]
	}
}

extension UIToolbar: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.toolbar]
	}
}

extension UITabBar: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.tabBar]
	}
}

extension UIProgressView: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.progress]
	}
}

extension UIButton: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		if (self as? ThemeButton) != nil {
			return [.filled, .button]
		} else {
			return [.button]
		}
	}
}

extension UITextField: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		if (self as? UISearchTextField) != nil {
			return [.textField, .searchField]
		} else {
			return [.textField]
		}
	}
}

extension UITextView: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.textView]
	}
}

extension UISegmentedControl: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.segmentedControl]
	}
}

extension UIDatePicker: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.datePicker]
	}
}

extension UISlider: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.slider]
	}
}

extension UIAlertController: ThemeCSSAutoSelector {
	public var cssAutoSelectors: [ThemeCSSSelector] {
		return [.alert]
	}
}
