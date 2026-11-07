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

  /// The minimum zoom range lower bound is `0.05`;
  /// values less than this will be clamped.
  public func canvasZoomRange(_ range: ClosedRange<Double>) -> some View {
//  public func canvasZoomRange(_ range: ClosedRange<Double>) -> ModifiedContent<Self, ZoomRangeModifier> {
    self.modifier(
      ZoomRangeModifier(
        range: range.clamped(to: Constants.zoomRangeConstrained)
      )
    )
  }
}
