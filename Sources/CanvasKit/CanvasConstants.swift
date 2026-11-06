//
//  CanvasConstants.swift
//  CanvasKit
//
//  Created by Dave Coleman on 27/4/2026.
//

import SwiftUI

//extension CanvasHandler {
  enum Constants {
    static let minZoomLowerBound: Double = 0.05
    static let minZoomUpperBound: Double = 90
    static var zoomRangeConstrained: ClosedRange<Double> {
      Self.minZoomLowerBound...Self.minZoomUpperBound
    }

    static let canvasAnchor: UnitPoint = .center
    static let canvasAlignment: Alignment = .center
  }
//}
