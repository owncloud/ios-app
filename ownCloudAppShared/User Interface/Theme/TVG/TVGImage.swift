//
//  TVGImage.swift
//  ownCloud
//
//  Created by Felix Schwarz on 12.04.18.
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
import PocketSVG

public class TVGImage: NSObject {
	static public let bundle = Bundle(for: TVGImage.self)
	static public let tvgIconsFolderURL = TVGImage.bundle.url(forResource: "tvg-icons", withExtension: nil)
	static public func URL(forResource: String? = nil, withExtension: String? = nil) -> URL? {
		return Self.bundle.url(forResource: forResource, withExtension: withExtension, subdirectory: "tvg-icons")
	}

	var imageString : String?
	var defaultValues : [String:String]?
	var attributes: [TVGImageAttribute.Name:TVGImageAttribute] = [:]
	var viewBox : CGRect?
	var bezierPathsByIdentifier : [String:[SVGBezierPath]] = [:]
	var bezierPathsBoundsByIdentifier : [String:CGRect] = [:]

	var imageName: String?

	public init?(with data: Data) {
		var attributes: [String:Any]?

		do {
			let tvgObject : Any = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions(rawValue: 0))

			if let tvgDict : Dictionary = tvgObject as? [String: Any] {
				imageString = tvgDict["image"] as? String
				defaultValues = tvgDict["defaults"] as? [String:String]
				attributes = tvgDict["attributes"] as? [String:Any]

				if (tvgDict["viewBox"] as? String) != nil {
					viewBox = NSCoder.cgRect(for: (tvgDict["viewBox"] as? String)!)
				}
			}
		} catch {
			Log.error("Error parsing TVG image: \(error)")

			return nil
		}

		super.init()

		if let attributes {
			for (key, value) in attributes {
				if let attributeDict = value as? [String:String],
				   let name = TVGImageAttribute.Name(rawValue: key) {
					self.attributes[name] = TVGImageAttribute(name:name, dict:attributeDict, image: self)
				}
			}
		}

		cssSelectors = [.tvgIcon]
	}

	public convenience init?(named name: String) {
		var resourceURL = TVGImage.URL(forResource: name, withExtension: "tvg")

		if let resourcePath = resourceURL?.path, !FileManager.default.fileExists(atPath: resourcePath) {
			resourceURL = Bundle.main.url(forResource: name, withExtension: "tvg")
		}

		if let resourcePath = resourceURL?.path, !FileManager.default.fileExists(atPath: resourcePath) {
			resourceURL = nil
		}

		if resourceURL == nil {
			resourceURL = Bundle.sharedAppBundle.url(forResource: name, withExtension: "tvg")
		}

		guard let resourceURL else {
			Log.error("Error locating TVG image \(name)")
			return nil
		}

		guard let data = try? Data(contentsOf: resourceURL) else {
			Log.error("Error reading TVG image \(name)")
			return nil
		}

		self.init(with: data)

		imageName = name

		if let imageName {
			cssSelectors = [.tvgIcon, ThemeCSSSelector(rawValue: imageName)]
		}
	}

	public func svgString(with variables: [String:String]? = nil) -> String? {
		var compiledString : String? = imageString

		if imageString != nil {
			var compiledValues : [String:String]?

			if (defaultValues != nil) || (variables != nil) {
				if defaultValues != nil {
					if variables != nil {
						compiledValues = [:]
						compiledValues?.merge(defaultValues!) { (_, new) in new }
						compiledValues?.merge(variables!) { (_, new) in new }
					} else {
						compiledValues = defaultValues!
					}
				} else {
					if variables != nil {
						compiledValues = variables!
					}
				}
			}

			if compiledValues != nil {
				for (searchString, replacementString) in compiledValues! {
					compiledString = compiledString?.replacingOccurrences(of: "{{" + searchString + "}}", with: replacementString)
				}
			}
		}

		return compiledString
	}

	public func svgBezierPaths(with variables: [String:String]? = nil, cacheFor identifier: String? = nil) -> (CGRect, [SVGBezierPath])? {
		var svgBezierPaths : [SVGBezierPath]?
		var pathBoundingRect : CGRect?

		// Generate SVG Bezier Paths
		if identifier != nil {
			OCSynchronized(self) {
				svgBezierPaths = bezierPathsByIdentifier[identifier!]
			}
		}

		if svgBezierPaths == nil {
			guard let svgString : String = self.svgString(with: variables) else {
				return nil
			}

			let bezierPaths : [SVGBezierPath] = SVGBezierPath.paths(fromSVGString: svgString)

			svgBezierPaths = bezierPaths

			if identifier != nil {
				OCSynchronized(self) {
					bezierPathsByIdentifier[identifier!] = bezierPaths
				}
			}
		}

		// Calculate bounding rect
		if svgBezierPaths != nil {
			if identifier != nil {
				OCSynchronized(self) {
					pathBoundingRect = bezierPathsBoundsByIdentifier[identifier!]
				}
			}

			if pathBoundingRect == nil {
				pathBoundingRect = SVGBoundingRectForPaths(svgBezierPaths!)

				if identifier != nil {
					OCSynchronized(self) {
						bezierPathsBoundsByIdentifier[identifier!] = pathBoundingRect
					}
				}
			}
		}

		if (svgBezierPaths == nil) || (pathBoundingRect == nil) {
			return nil
		}

		return (pathBoundingRect!, svgBezierPaths!)
	}

	public func attribute(_ name: TVGImageAttribute.Name) -> TVGImageAttribute? {
		return attributes[name]
	}

	public func image(fitInSize: CGSize, cacheFor identifier: String? = nil, themeCollection: ThemeCollection? = nil) -> UIImage? {
		var image : UIImage?

		if (fitInSize.width <= 0) || (fitInSize.height <= 0) {
			Log.debug("Image can't be rendered at size \(fitInSize)")
			return nil
		}

		let variables: [String:String]? = themeCollection?.iconColors

		guard let (pathBoundingRect, bezierPaths) = svgBezierPaths(with: variables, cacheFor: identifier) else {
			return nil
		}

		let fittingSize : CGSize = SVGAdjustCGRectForContentsGravity(CGRect(origin: CGPoint.zero, size: fitInSize), (viewBox != nil) ? viewBox!.size : pathBoundingRect.size, CALayerContentsGravity.resizeAspect.rawValue).size

		let overwriteFillColor = (themeCollection != nil) ? attribute(.fill)?.color(for: themeCollection!)?.cgColor : nil
		let overwriteStrokeColor = (themeCollection != nil) ? attribute(.stroke)?.color(for: themeCollection!)?.cgColor : nil

		image = UIImage.imageWithSize(size: fittingSize, scale: UIScreen.main.scale) { (rect) in
			if let graphicsContext = UIGraphicsGetCurrentContext() {
				var actualRect = rect

				if let viewBox = self.viewBox {
					actualRect.size.width  = pathBoundingRect.size.width * (fittingSize.width / viewBox.size.width)
					actualRect.size.height = pathBoundingRect.size.height * (fittingSize.height / viewBox.size.height)
				}

				// Draw SVG paths, overwriting fill and stroke colors if needed
				SVGDrawPathsWithBlock(bezierPaths, graphicsContext, actualRect, { svgPath in
					let svgFillColor = svgPath.svgAttributes["fill"] as! CGColor?
					if let fillColor = overwriteFillColor ?? svgFillColor, fillColor.alpha > 0,
					   svgFillColor != nil ? svgFillColor!.alpha > 0 : true { // prevent 'fill="none"' paths from being filled
					   	// respect fill-rule (only implemented by PocketSVG for SVGLayer, but not SVGDrawPathsWithBlock)
						if (svgPath.svgAttributes["fill-rule"] as? String) == "evenodd" {
							svgPath.usesEvenOddFillRule = true
						}

						// set color & fill
						graphicsContext.setFillColor(fillColor)
						svgPath.fill()
					}

					let svgStrokeColor = svgPath.svgAttributes["stroke"] as! CGColor?
					if let strokeColor = overwriteStrokeColor ?? svgStrokeColor, strokeColor.alpha > 0,
					   svgStrokeColor != nil ? svgStrokeColor!.alpha > 0 : true { // prevent 'stroke="none"' paths from being drawn
					   	// respect stroke-linecap (only implemented by PocketSVG for SVGLayer, but not SVGDrawPathsWithBlock)
						if let strokeLineCap = svgPath.svgAttributes["stroke-linecap"] as? String {
							switch strokeLineCap {
								case "round":
									svgPath.lineCapStyle = .round
								case "square":
									svgPath.lineCapStyle = .square
								default:
									svgPath.lineCapStyle = .butt
							}
						}
						// respect stroke-linejoin (only implemented by PocketSVG for SVGLayer, but not SVGDrawPathsWithBlock)
						if let strokeLineJoin = svgPath.svgAttributes["stroke-linejoin"] as? String {
							switch strokeLineJoin {
								case "round":
									svgPath.lineJoinStyle = .round
								case "bevel":
									svgPath.lineJoinStyle = .bevel
								default:
									svgPath.lineJoinStyle = .miter
							}
						}

						// respect stroke-miterlimit (only implemented by PocketSVG for SVGLayer, but not SVGDrawPathsWithBlock)
						if let strokeMiterLimit = (svgPath.svgAttributes["stroke-miterlimit"] as? NSString)?.doubleValue {
							svgPath.miterLimit = strokeMiterLimit
						}

						// respect stroke-dasharray (only implemented by PocketSVG for SVGLayer, but not SVGDrawPathsWithBlock)
						if let dashPattern = (svgPath.svgAttributes["stroke-dasharray"] as? String)?.components(separatedBy: ",").map({ (component) in return CGFloat((component.replacingOccurrences(of: " ", with: "") as NSString).doubleValue) }) {
							svgPath.setLineDash(dashPattern, count: dashPattern.count, phase: 0)
						}

						// set color & stroke
						graphicsContext.setStrokeColor(strokeColor)
						svgPath.stroke()
					}
				})

				// SVGDrawPaths(bezierPaths, graphicsContext, actualRect, fillCGColor, strokeCGColor) // uses fill and stroke colors only as a last fallback
			}
		}

		return image
	}

	public func shapeLayers(fitInSize: CGSize, with variables: [String:String]? = nil, cacheFor identifier: String? = nil) -> CALayer? {
		return nil
	}

	public func flushCaches() {
		OCSynchronized(self) {
			bezierPathsByIdentifier.removeAll()
			bezierPathsBoundsByIdentifier.removeAll()
		}
	}
}

public extension ThemeCSSSelector {
	static let tvgIcon = ThemeCSSSelector(rawValue: "tvgIcon")
}
