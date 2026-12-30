//
//  PDFThumbnailCollectionViewCell.swift
//  ownCloud
//
//  Created by Michael Neuwert on 04.10.2018.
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
import PDFKit
import ownCloudAppShared

class PDFThumbnailCollectionViewCell: UICollectionViewCell {
    static let identifier = "PDFThumbnailCollectionViewCell"

    fileprivate let pageLabelBottomMargin: CGFloat = 5
    fileprivate let pageLabelHeightMultiplier: CGFloat = 0.1

    var imageView: UIImageView?
    var pageLabel: UILabel?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupSubviews()
    }

    fileprivate func setupSubviews() {
        self.backgroundColor = UIColor.lightGray

        imageView = UIImageView()
        imageView?.translatesAutoresizingMaskIntoConstraints = false
        imageView?.contentMode = .scaleAspectFit
        self.contentView.addSubview(imageView!)

        pageLabel = UILabel()
        pageLabel?.backgroundColor = UIColor.clear
        pageLabel?.textColor = UIColor.black
        pageLabel?.textAlignment = .center
        pageLabel?.font = UIFont.systemFont(ofSize: 12, weight: UIFont.Weight.semibold)
        pageLabel?.translatesAutoresizingMaskIntoConstraints = false
        self.imageView?.addSubview(pageLabel!)

        imageView!.topAnchor.constraint(equalTo: self.contentView.topAnchor).isActive = true
        imageView!.bottomAnchor.constraint(equalTo: self.contentView.bottomAnchor).isActive = true
        imageView!.leftAnchor.constraint(equalTo: self.contentView.leftAnchor).isActive = true
        imageView!.rightAnchor.constraint(equalTo: self.contentView.rightAnchor).isActive = true

        pageLabel!.bottomAnchor.constraint(equalTo: imageView!.bottomAnchor, constant: -pageLabelBottomMargin).isActive = true
        pageLabel!.rightAnchor.constraint(equalTo: imageView!.rightAnchor).isActive = true
        pageLabel!.leftAnchor.constraint(equalTo: imageView!.leftAnchor).isActive = true
        pageLabel!.heightAnchor.constraint(equalTo: imageView!.heightAnchor, multiplier:pageLabelHeightMultiplier).isActive = true

	PointerEffect.install(on: self, effectStyle: .hoverScaled)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        self.imageView?.image = nil
        self.pageLabel?.text = ""
    }
}
