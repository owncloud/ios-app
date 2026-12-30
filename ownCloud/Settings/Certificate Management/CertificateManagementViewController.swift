//
//  CertificateManagementViewController.swift
//  ownCloud
//
//  Created by Felix Schwarz on 22.08.18.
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
import ownCloudSDK
import ownCloudAppShared

open class CertificateManagementRow : StaticTableViewRow {
	var certificate : OCCertificate?
}

class CertificateManagementViewController: StaticTableViewController {
	override func viewDidLoad() {

		super.viewDidLoad()

		self.navigationItem.title = OCLocalizedString("Certificates", nil)

		if let userAcceptedCertificates = OCCertificate.userAcceptedCertificates {
			let uacSection = StaticTableViewSection(headerTitle: OCLocalizedString("User-approved certificates", nil))

			for certificate in userAcceptedCertificates {
				var shortReason = OCLocalizedString("Approved", nil)

				if let userAcceptedReason = certificate.userAcceptedReason {
					switch userAcceptedReason {
						case .autoAccepted:
							shortReason = OCLocalizedString("Auto-approved", nil)

						case .userAccepted: break
						default: break
					}
				}

				let approvalDate = shortReason + " " + ((certificate.userAcceptedDate==nil) ? " \(OCLocalizedString("undated", nil))" : DateFormatter.localizedString(from: certificate.userAcceptedDate!, dateStyle: .medium, timeStyle: .short))
				let certificateRow = CertificateManagementRow(subtitleRowWithAction: { (row, _) in
					let certificateDetailsViewController = ThemeCertificateViewController(certificate: certificate, compare: nil)
					row.viewController?.navigationController?.pushViewController(certificateDetailsViewController, animated: true)
				}, title: certificate.hostName ?? "", subtitle: approvalDate, accessoryType: .disclosureIndicator)

				certificateRow.certificate = certificate

				uacSection.add(row: certificateRow)
			}

			self.addSection(uacSection)
		}
	}

	override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		return UISwipeActionsConfiguration(actions: [UIContextualAction(style: .destructive, title: OCLocalizedString("Revoke approval", nil), handler: { [weak self] (_, _, completionHandler) in
			if let certificateRow = self?.staticRowForIndexPath(indexPath) as? CertificateManagementRow {
				certificateRow.certificate?.userAccepted = false

				certificateRow.section?.remove(rows: [certificateRow], animated: true)

				if (OCCertificate.userAcceptedCertificates?.count ?? 0) == 0 {
					self?.navigationController?.popViewController(animated: true)
				}
			}

			completionHandler(true)
		})])
	}
}
