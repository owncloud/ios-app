//
//  OCLicenseAppStoreReceiptInAppPurchase.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 03.12.19.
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

#ifndef DISABLE_APPSTORE_LICENSING

#import "OCLicenseAppStoreReceiptInAppPurchase.h"
#import "OCASN1.h"

@implementation OCLicenseAppStoreReceiptInAppPurchase

- (OCLicenseAppStoreReceiptParseError)parseField:(OCLicenseAppStoreReceiptFieldType)fieldType withContents:(OCASN1 *)contents
{
	switch (fieldType)
	{
		case OCLicenseAppStoreReceiptFieldTypeIAPQuantity:
			_quantity = contents.integer;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPProductID:
			_productID = contents.UTF8String;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPPurchaseDate:
			_purchaseDate = contents.RFC3339Date;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPOriginalPurchaseDate:
			_originalPurchaseDate = contents.RFC3339Date;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPSubscriptionExpirationDate:
			_subscriptionExpirationDate = contents.RFC3339Date;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPTransactionID:
			self->_transactionID = contents.UTF8String;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPOriginalTransactionID:
			self->_originalTransactionID = contents.UTF8String;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPCancellationDate:
			self->_cancellationDate = contents.RFC3339Date;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPWebOrderLineItemID:
			self->_webOrderLineItemID = contents.integer;
		break;

		case OCLicenseAppStoreReceiptFieldTypeIAPSubscriptionInIntroOfferPeriod:
			self->_subscriptionInIntroOfferPeriod = contents.integer;
		break;

		default:
		break;
	}

	return (OCLicenseAppStoreReceiptParseErrorNone);
}

- (NSString *)description
{
	return ([NSString stringWithFormat:@"<%@: %p, quantity: %@, productID: %@, purchaseDate: %@, originalPurchaseDate: %@, cancellationDate: %@, subscriptionExpirationDate: %@, subscriptionInIntroOfferPeriod: %@, webOrderLineItemID: %@, transactionID: %@, originalTransactionID: %@>", NSStringFromClass(self.class), self, _quantity, _productID, _purchaseDate, _originalPurchaseDate, _cancellationDate, _subscriptionExpirationDate, _subscriptionInIntroOfferPeriod, _webOrderLineItemID, _transactionID, _originalTransactionID]);
}

@end

#endif /* DISABLE_APPSTORE_LICENSING */
