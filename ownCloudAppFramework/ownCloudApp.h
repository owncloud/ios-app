//
//  ownCloudApp.h
//  ownCloudApp
//
//  Created by Felix Schwarz on 21.05.19.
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

#import <UIKit/UIKit.h>
#import "DisplaySettings.h"

//! Project version number for ownCloudApp.
FOUNDATION_EXPORT double ownCloudAppVersionNumber;

//! Project version string for ownCloudApp.
FOUNDATION_EXPORT const unsigned char ownCloudAppVersionString[];

// In this header, you should import all the public headers of your framework using statements like #import <ownCloudApp/PublicHeader.h>
#import <ownCloudApp/DisplaySettings.h>
#import <ownCloudApp/NSData+Encoding.h>
#import <ownCloudApp/OCCore+BundleImport.h>
#import <ownCloudApp/OCBookmark+AppExtensions.h>
#import <ownCloudApp/OCSearchSegment.h>
#import <ownCloudApp/OCQueryCondition+SearchSegmenter.h>
#import <ownCloudApp/NSObject+AnnotatedProperties.h>
#import <ownCloudApp/NSDate+RFC3339.h>
#import <ownCloudApp/NSDate+ComputedTimes.h>

#import <ownCloudApp/UIViewController+HostBundleID.h>

#import <ownCloudApp/OCBookmark+FPServices.h>
#import <ownCloudApp/OCVault+FPServices.h>
#import <ownCloudApp/OCCore+FPServices.h>
#import <ownCloudApp/OCFileProviderService.h>
#import <ownCloudApp/OCFileProviderServiceSession.h>
#import <ownCloudApp/OCFileProviderServiceStandby.h>
#import <ownCloudApp/OCFileProviderSettings.h>

#import <ownCloudApp/OCLicenseTypes.h>
#import <ownCloudApp/OCLicenseManager.h>
#import <ownCloudApp/OCLicenseObserver.h>

#import <ownCloudApp/OCLicenseFeature.h>
#import <ownCloudApp/OCLicenseProduct.h>

#import <ownCloudApp/OCLicenseProvider.h>
#import <ownCloudApp/OCLicenseEntitlement.h>
#import <ownCloudApp/OCLicenseOffer.h>
#import <ownCloudApp/OCLicenseDuration.h>
#import <ownCloudApp/OCLicenseTransaction.h>

#import <ownCloudApp/OCLicenseAppStoreProvider.h>
#import <ownCloudApp/OCLicenseAppStoreItem.h>
#import <ownCloudApp/OCLicenseAppStoreReceipt.h>
#import <ownCloudApp/OCLicenseAppStoreReceiptInAppPurchase.h>

#import <ownCloudApp/OCLicenseEnterpriseProvider.h>

#import <ownCloudApp/OCLicenseEMMProvider.h>

#import <ownCloudApp/OCLicenseQAProvider.h>
#import <ownCloudApp/OCLicenseFreeProvider.h>

#import <ownCloudApp/OCLicenseEnvironment.h>
#import <ownCloudApp/OCCore+LicenseEnvironment.h>

#import <ownCloudApp/NotificationManager.h>
#import <ownCloudApp/NotificationMessagePresenter.h>
#import <ownCloudApp/NotificationAuthErrorForwarder.h>

#import <ownCloudApp/Branding.h>
#import <ownCloudApp/OCThemeValues.h>
#import <ownCloudApp/AppLockSettings.h>

#import <ownCloudApp/OCViewHost.h>
#import <ownCloudApp/OCImage+ViewProvider.h>
#import <ownCloudApp/OCResourceTextPlaceholder+ViewProvider.h>
#import <ownCloudApp/OCCircularContentView.h>
#import <ownCloudApp/OCCircularImageView.h>
#import <ownCloudApp/UIImage+ViewProvider.h>

#import <ownCloudApp/VFSManager.h>

#import <ownCloudApp/OCSavedSearch.h>
#import <ownCloudApp/OCVault+SavedSearches.h>

#import <ownCloudApp/OCSidebarItem.h>
#import <ownCloudApp/OCVault+SidebarItems.h>

#import <ownCloudApp/ConfidentialManager.h>

#import <ownCloudApp/NSURL+OCVaultTools.h>
