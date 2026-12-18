//
//  OCShare+UniversalItemListCellContentProvider.swift
//  ownCloudAppShared
//
//  Created by Felix Schwarz on 05.01.23.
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
import ownCloudSDK

extension OCShare: UniversalItemListCellContentProvider {
	public func provideContent(for cell: UniversalItemListCell, context: ClientContext?, configuration: CollectionViewCellConfiguration?, updateContent: @escaping UniversalItemListCell.ContentUpdater) {
		let content = UniversalItemListCell.Content(with: self)
		var isFile = (itemType == .file)
		let showManagementView = (configuration?.style.options[.showManagementView] as? Bool) ?? false
		let withoutDisclosure = (configuration?.style.options[.withoutDisclosure] as? Bool) ?? false
		// let sharedItemProvider = (configuration?.style.options[.sharedItemProvider] as? ItemProvider)
		// let sharedItem = sharedItemProvider?()

		// Title
		if !showManagementView {
			if itemLocation.isDriveRoot, let driveID = itemLocation.driveID, let drive = context?.core?.drive(withIdentifier: driveID, attachedOnly: false), let driveName = drive.name {
				content.title = .drive(name: driveName)
			} else if let name = itemLocation.lastPathComponent {
				content.title = isFile ? .file(name: name) : .folder(name: name)
			} else if type == .remote, let name = (name as? NSString)?.lastPathComponent {
				// For federated shares
				isFile = name.contains(".") // No other hint (folders also don't have a trailing "/" in their name), so taking best shot based on existance of a .
				content.title = isFile ? .file(name: name) : .folder(name: name)
			}
		}

		// Icon
		if let mimeType = itemMIMEType, isFile {
			content.icon = .mime(type: mimeType, fileName: itemLocation.lastPathComponent)
		} else {
			content.icon = isFile ? .file : (itemLocation.isDriveRoot ? .drive : .folder)
		}

		// Details
		var detailText: String?
		var detailToken: String?
		var detailExtraItems: [SegmentViewItem]?

		switch category {
			case .withMe:
				let ownerName = owner?.displayName ?? owner?.userName ?? ""
				detailText = OCLocalizedFormat("Shared by {{owner}}", [ "owner" : ownerName ])

			case .byMe:
				if showManagementView {
					// Management view
					var roleName: String?
					var matchingRole: OCShareRole?

					if let core = context?.core {
						matchingRole = core.matching(for: self, from: context?.sharingRoles)

						if let matchingRole {
							// Name of determined role
							roleName = matchingRole.localizedName
						}

						if itemLocation.isDriveRoot {
							detailToken = self.sharePermissions?.first?.localizedDriveRoleName
						}
					}

					if type != .link {
						// Group + User shares
						if let user = recipient?.user {
							if let displayName = user.displayName {
	 							content.title = .text(displayName)
							}
							detailText = user.userName ?? OCLocalizedString("User", nil)
						} else if let displayName = recipient?.displayName {
							content.title = .text(displayName)
						}

						if let roleName {
							detailText = roleName
						}
					} else {
						// Link shares
						content.title = .text(((name?.count ?? 0 > 0) ? name : nil) ?? token ?? OCLocalizedString("Link", nil))

						if let urlString = url?.absoluteString, urlString.count > 0 {
							if let roleName {
								detailText = "\(roleName) | \(urlString)"
							} else {
								detailText = urlString
							}
						}
					}
				} else {
					// Overview
					if type != .link {
						let recipientName = recipient?.displayName ?? ""
						var recipients: String
						if let otherItemShares, otherItemShares.count > 0 {
							var recipientNames : [String] = [ recipientName ]
							for otherItemShare in otherItemShares {
								if let otherRecipientName = otherItemShare.recipient?.displayName {
									recipientNames.append(otherRecipientName)
								}
							}
							recipients = OCLocalizedFormat("Shared with {{recipients}}", [ "recipients" : recipientNames.joined(separator: ", ") ])
						} else {
							recipients = OCLocalizedFormat("Shared with {{recipient}}", [ "recipient" : recipientName ])
						}
						detailText = recipients
					} else {
						if let urlString = url?.absoluteString, urlString.count > 0 {
							if let name, name.count > 0 {
								detailText = "\(name) | \(urlString)"
							} else {
								detailText = urlString
							}
						}
					}
				}

				if let expirationDate {
					let prettyExpirationDate = OCItem.compactDateFormatter.string(from: expirationDate)
					let accessibleExpirationDate = OCItem.accessibilityDateFormatter.string(from: expirationDate)

					let expirationDateIconSegment = SegmentViewItem(with: OCSymbol.icon(forSymbolName: "calendar"))
					expirationDateIconSegment.insets = NSDirectionalEdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 0)

					let expirationDateSegment = SegmentViewItem(with: nil, title: OCLocalizedFormat("Expires {{expirationDate}}", ["expirationDate" : prettyExpirationDate]), style: .plain, titleTextStyle: .footnote, accessibilityLabel: OCLocalizedFormat("Expires {{expirationDate}}", ["expirationDate" : accessibleExpirationDate]))
					expirationDateSegment.insets = .zero

					detailExtraItems = [
						expirationDateIconSegment,
						expirationDateSegment
					]
				}

			default: break
		}

		var detailSegments: [SegmentViewItem] = []

		if let detailToken {
			detailSegments.append(.token(detailToken))
		}

		if let detailText {
			detailSegments.append(.detailText(detailText))
		}

		if let detailExtraItems {
			detailSegments.append(contentsOf: detailExtraItems)
		}

		content.details = detailSegments

		if showManagementView {
			// Management view
			switch type {
				case .userShare:
					if let recipientUser = recipient?.user {
						let avatarRequest = OCResourceRequestAvatar(for: recipientUser, maximumSize: OCAvatar.defaultSize, scale: 0, waitForConnectivity: false)
						content.icon = .resource(request: avatarRequest)
					}

				case .groupShare:
					if recipient?.group != nil, let groupIcon = OCSymbol.icon(forSymbolName: "person.3.fill") {
						content.icon = .icon(image: groupIcon)
					}

				case .link:
					if let linkIcon = OCSymbol.icon(forSymbolName: "link") {
						content.icon = .icon(image: linkIcon)
					}

				default: break
			}
		} else {
			// Retrieve icon
			if ((category == .withMe) && (effectiveState == .accepted)) ||
			   ((category == .byMe) && isFile) {
				let tokenArray: NSMutableArray = NSMutableArray()

				if let trackItemToken = context?.core?.trackItem(at: itemLocation, trackingHandler: { [weak cell] error, item, isInitial in
					if let item, let cell {
						let updatedContent = UniversalItemListCell.Content(with: content)

						OnMainThread {
							updatedContent.icon = .resource(request: OCResourceRequestItemThumbnail.request(for: item, maximumSize: cell.thumbnailSize, scale: 0, waitForConnectivity: true, changeHandler: nil))
							updatedContent.onlyFields = .icon

							if !updateContent(updatedContent) {
								tokenArray.removeAllObjects() // Drop token, end tracking
							}
						}
					}
				}) {
					tokenArray.add(trackItemToken)
				}

				cell.contentProviderUserInfo = tokenArray
			}
		}

		if category == .byMe {
			if type == .link {
				let (_, copyToClipboardAccessory) = cell.makeAccessoryButton(accessibilityLabel: OCLocalizedString("Copy to clipboard", nil), cssSelectors: [.accessory, .copyToClipboard], provideAccessibilityCustomAction: true, action: OCAction(title: OCLocalizedString("Copy", nil), icon: OCSymbol.icon(forSymbolName: "list.clipboard"), action: { [weak self, weak context] _, _, done in
					if let self {
						if self.copyToClipboard(), let presentationViewController = context?.presentationViewController {
							_ = NotificationHUDViewController(on: presentationViewController, title: self.name ?? OCLocalizedString("Public Link", nil), subtitle: OCLocalizedString("URL was copied to the clipboard", nil))
						}
					}
					done(nil)
				}))

				var accessories = [ copyToClipboardAccessory ]

				if showManagementView {
					if !withoutDisclosure {
						accessories.append(.disclosureIndicator())
					}
				} else {
					accessories.append(cell.revealButtonAccessory)
				}

				content.accessories = accessories
			} else {
				if showManagementView {
					if !withoutDisclosure {
						content.accessories = [
							.disclosureIndicator()
						]
					}
				} else {
					content.accessories = [
						cell.revealButtonAccessory
					]
				}
			}
		}

		if category == .withMe, let effectiveState {
			var accessories: [UICellAccessory] = []
			let omitLongActions = (effectiveState == .pending) && (UITraitCollection.current.horizontalSizeClass == .compact)

			let makeDecisionAction: (_ accept: Bool) -> Void = { [weak self, weak context] accept in
				if let self, let context, let core = context.core {
					core.makeDecision(on: self, accept: accept, completionHandler: { error in
					})
				}
			}

			if !omitLongActions, offerAcceptAction {
				let (_, accessory) = cell.makeAccessoryButton(accessibilityLabel: OCLocalizedString("Accept share", nil), cssSelectors: [.accessory, .accept], provideAccessibilityCustomAction: false, action: OCAction(title: label(for: .accept, in: context), icon: OCSymbol.icon(forSymbolName: iconName(for: .accept, in: context)), action: { _, _, done in
					makeDecisionAction(true)
					done(nil)
				}))

				accessories.append(accessory)
			}

			if !omitLongActions, offerDeclineAction {
				let (_, accessory) = cell.makeAccessoryButton(accessibilityLabel: OCLocalizedString("Decline share", nil), cssSelectors: [.accessory, .decline], provideAccessibilityCustomAction: false, action: OCAction(title: label(for: .decline, in: context), icon: OCSymbol.icon(forSymbolName: iconName(for: .decline, in: context)), action: { _, _, done in
					makeDecisionAction(false)
					done(nil)
				}))

				accessories.append(accessory)
			}

			if omitLongActions, let menuItems = composeContextMenuItems(in: nil, location: .contextMenuItem, with: context) {
				let menu = UIMenu(children: menuItems)
				let (_, accessory) = UICellAccessory.borderedButton(image: OCSymbol.icon(forSymbolName: "ellipsis.circle"), accessibilityLabel: OCLocalizedString("Accept or decline", nil), cssSelectors: [.accessory, .action], menu: menu)
				accessories.append(accessory)
			}

			if effectiveState == .accepted {
				accessories.append(cell.revealButtonAccessory)
			}

			content.accessories = accessories
		}

		_ = updateContent(content)
	}
}

extension OCShare {
	static func registerUniversalCellProvider() {
		let shareCellRegistration = UICollectionView.CellRegistration<UniversalItemListCell, CollectionViewController.ItemRef> { (cell, indexPath, collectionItemRef) in
			collectionItemRef.ocCellConfiguration?.configureCell(for: collectionItemRef, with: { itemRecord, item, cellConfiguration in
				if let share = OCDataRenderer.default.renderItem(item, asType: .share, error: nil, withOptions: nil) as? OCShare {
					cell.fill(from: share, context: cellConfiguration.clientContext, configuration: cellConfiguration)
				}
			})
		}

		CollectionViewCellProvider.register(CollectionViewCellProvider(for: .share, with: { collectionView, cellConfiguration, itemRecord, itemRef, indexPath in
			return collectionView.dequeueConfiguredReusableCell(using: shareCellRegistration, for: indexPath, item: itemRef)
		}))
	}
}

extension ThemeCSSSelector {
	static let copyToClipboard = ThemeCSSSelector(rawValue: "copyToClipboard")
	static let accept = ThemeCSSSelector(rawValue: "accept")
	static let decline = ThemeCSSSelector(rawValue: "decline")
}
