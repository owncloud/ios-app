//
//  OCLicenseTransaction.m
//  ownCloudApp
//
//  Created by Felix Schwarz on 05.12.19.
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

#import "OCLicenseTransaction.h"
#import "OCLicenseManager.h"
#import "OCLicenseProvider.h"
#import "OCLicenseProduct.h"

@implementation OCLicenseTransaction

+ (instancetype)transactionWithProvider:(nullable OCLicenseProvider *)provider identifier:(OCLicenseTransactionIdentifier)identifier type:(OCLicenseType)type quantity:(NSInteger)quantity name:(NSString *)name productIdentifier:(nullable OCLicenseProductIdentifier)productIdentifier date:(nullable NSDate *)date endDate:(nullable NSDate *)endDate cancellationDate:(nullable NSDate *)cancellationDate
{
	OCLicenseTransaction *transaction = [OCLicenseTransaction new];

	transaction.provider = provider;

	transaction.identifier = identifier;
	transaction.type = type;

	transaction.quantity = quantity;
	transaction.name = name;

	transaction.productIdentifier = productIdentifier;
	transaction.date = date;
	transaction.endDate = endDate;
	transaction.cancellationDate = cancellationDate;

	return (transaction);
}

+ (instancetype)transactionWithProvider:(nullable OCLicenseProvider *)provider tableRows:(NSArray<NSDictionary<NSString *, id> *> *)tableRows
{
	OCLicenseTransaction *transaction = [OCLicenseTransaction new];

	transaction.provider = provider;
	transaction.tableRows = tableRows;

	return (transaction);
}

+ (NSDateFormatter *)localizedDateFormatter
{
	static NSDateFormatter *dateFormatter;
	static dispatch_once_t onceToken;

	dispatch_once(&onceToken, ^{
		dateFormatter = [[NSDateFormatter alloc] init];

		dateFormatter.dateStyle = NSDateFormatterMediumStyle;
		dateFormatter.timeStyle = NSDateFormatterMediumStyle;
		dateFormatter.locale = NSLocale.currentLocale;
	});

	return (dateFormatter);
}

- (OCLicenseProduct *)product
{
	return ([self.provider.manager productWithIdentifier:self.productIdentifier]);
}

- (NSArray<NSDictionary<NSString *,id> *> *)tableRows
{
	if (_tableRows == nil)
	{
		NSMutableArray<NSDictionary<NSString *,id> *> *tableRows = [@[
			@{ OCLocalizedString(@"Type", nil) 	: [OCLicenseProduct stringForType:self.type] 	},
			@{ OCLocalizedString(@"Quantity", nil) : @(self.quantity) 				}
		] mutableCopy];

		if (_name != nil)
		{
			[tableRows insertObject:@{
				OCLocalizedString(@"Product", nil)	: _name
			} atIndex:0];
		}

		if (_date != nil)
		{
			[tableRows addObject:@{
				OCLocalizedString(@"Date", nil)	 : _date
			}];
		}

		if (_cancellationDate != nil)
		{
			[tableRows addObject:@{
				OCLocalizedString(@"Cancelled", nil): _cancellationDate
			}];
		}

		if (_endDate != nil)
		{
			[tableRows addObject:@{
				OCLocalizedString(@"Ends", nil)	: _endDate
			}];
		}

		_tableRows = tableRows;
	}

	return (_tableRows);
}

- (NSArray<NSDictionary<NSString *,NSString *> *> *)displayTableRows
{
	if (_displayTableRows == nil)
	{
		NSArray<NSDictionary<NSString *,id> *> *tableRows = nil;

		if (((tableRows = self.tableRows) != nil) && (tableRows.count > 0))
		{
			NSMutableArray<NSDictionary<NSString *, NSString *> *> *displayTableRows = [NSMutableArray new];

			for (NSDictionary<NSString *,id> *tableRow in tableRows)
			{
				NSMutableDictionary<NSString *, NSString *> *row = [NSMutableDictionary new];

				[tableRow enumerateKeysAndObjectsUsingBlock:^(NSString * _Nonnull key, id  _Nonnull obj, BOOL * _Nonnull stop) {
					if ([obj isKindOfClass:NSNumber.class])
					{
						obj = ((NSNumber *)obj).stringValue;
					}

					if ([obj isKindOfClass:NSDate.class])
					{
						obj = [[OCLicenseTransaction localizedDateFormatter] stringFromDate:obj];
					}

					if (![obj isKindOfClass:NSString.class])
					{
						obj = ((NSObject *)obj).description;
					}

					row[OCLocalizedString(key, nil)] = obj;
				}];

				[displayTableRows addObject:row];
			}

			_displayTableRows = displayTableRows;
		}
	}

	return (_displayTableRows);
}

- (NSString *)description
{
	return ([NSString stringWithFormat:@"<%@: %p, %@>", NSStringFromClass(self.class), self, self.displayTableRows]);
}

@end
