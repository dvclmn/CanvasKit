//
//  CanvasExtensions.swift
//  CanvasKit
//
//  Created by Dave Coleman on 4/4/2026.
//

private import CoreTools
import SwiftUI

struct ZoomRangeModifier: ViewModifier {

  let range: ClosedRange<Double>
  func body(content: Content) -> some View {
    content.environment(\.zoomRange, range)
  }
}

extension View {

  /// Clamps supplied value to the supported upper/lower bound
  /// and updates the `zoomRange` environment value 
  public func canvasZoomRange(_ range: ClosedRange<Double>) -> some View {
    self.modifier(
      ZoomRangeModifier(
        range: range.clamped(to: Constants.permittedZoomRange)
      )
    )
  }
}
