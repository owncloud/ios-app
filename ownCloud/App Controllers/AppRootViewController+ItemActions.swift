//
//  AppRootViewController+ItemActions.swift
//  ownCloud
//
//  Created by Felix Schwarz on 21.11.22.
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

import UIKit
import ownCloudSDK
import ownCloudAppShared

extension AppRootViewController: ViewItemAction {
	public func provideViewer(for item: OCDataItem, context: ClientContext) -> UIViewController? {
		let queryDatasource = context.queryDatasource ?? context.query?.queryResultsDataSource

		guard let item = item as? OCItem, context.core != nil else {
			return nil
		}

		let itemViewController = DisplayHostViewController(clientContext: context, selectedItem: item, queryDataSource: queryDatasource)
		itemViewController.hidesBottomBarWhenPushed = true
		itemViewController.progressSummarizer = context.progressSummarizer
		itemViewController.view.secureView(core: context.core)

		return itemViewController
	}
}

extension AppRootViewController: MoreItemAction {
	public func moreOptions(for item: OCDataItem, at locationIdentifier: OCExtensionLocationIdentifier, context: ClientContext, sender: AnyObject?) -> Bool {
		guard let sender = sender, let core = context.core, let item = item as? OCItem else {
			return false
		}
		let originatingViewController : UIViewController = context.originatingViewController ?? self
		let actionsLocation = OCExtensionLocation(ofType: .action, identifier: locationIdentifier)
		let actionContext = ActionContext(viewController: originatingViewController, clientContext: context, core: core, query: context.query, items: [item], location: actionsLocation, sender: sender)

		if let moreViewController = Action.cardViewController(for: item, with: actionContext, progressHandler: context.actionProgressHandlerProvider?.makeActionProgressHandler(), completionHandler: nil) {
			originatingViewController.present(asCard: moreViewController, animated: true)
		}

		return true
	}
}
