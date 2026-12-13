//
//  CanvasTransform+Zoom.swift
//  CanvasKit
//
//  Created by Dave Coleman on 19/11/2026.
//

import Foundation

extension CanvasTransform {

  /// Compensate for centre-based scaling in viewport points. Use the actual
  /// scale ratio after clamping so repeated input at a limit cannot cause pan.
  mutating func preserveZoomFocus(
    _ focus: Point<ViewportSpace>,
    layoutCentre: Point<ViewportSpace>,
    previousScale: Double,
  ) {
    guard scale != previousScale else { return }
    let correction = 1 - scale / previousScale
    let dx = focus.x - layoutCentre.x - translation.width
    let dy = focus.y - layoutCentre.y - translation.height
    guard dx.isFinite, dy.isFinite else { return }
    translation += Size<ViewportSpace>(width: dx, height: dy) * correction
  }

  /// The scale CanvasView renders for the range supplied to `canvasZoomRange(_:)`.
  /// A non-positive or non-finite scale starts at actual size before clamping.
  public func effectiveScale(in zoomRange: ClosedRange<Double>) -> Double {
    let range = zoomRange.clamped(to: Constants.permittedZoomRange)
    let validScale = scale.isFinite && scale > 0 ? scale : 1
    return min(max(validScale, range.lowerBound), range.upperBound)
  }

  /// Sets an absolute scale, preserving translation and rotation.
  ///
  /// A scale of `1` is actual size. The requested scale is clamped to the
  /// canvas's zoom range. Invalid scales and ranges leave the transform unchanged.
  public mutating func zoom(to scale: Double, zoomRange: ClosedRange<Double>) {
    guard scale.isFinite, scale > 0, Self.isValidZoomRange(zoomRange) else { return }
    self.scale = min(max(scale, zoomRange.lowerBound), zoomRange.upperBound)
  }

  /// Increases the scale by a factor, preserving translation and rotation.
  ///
  /// The default factor is `1.2`. Supply the same zoom range as the canvas.
  /// The starting scale is clamped to that range, using `1` if it is invalid.
  /// An invalid range or a factor that is non-finite or at most `1` leaves
  /// the transform unchanged.
  public mutating func zoomIn(
    by factor: Double = 1.2,
    zoomRange: ClosedRange<Double>,
  ) {
    guard factor.isFinite, factor > 1 else { return }
    stepZoom(by: factor, zoomRange: zoomRange)
  }

  /// Decreases the scale by dividing by a factor, preserving translation
  /// and rotation. Uses the same defaults and validation as
  /// ``zoomIn(by:zoomRange:)``.
  public mutating func zoomOut(
    by factor: Double = 1.2,
    zoomRange: ClosedRange<Double>,
  ) {
    guard factor.isFinite, factor > 1 else { return }
    stepZoom(by: 1 / factor, zoomRange: zoomRange)
  }

  private mutating func stepZoom(by multiplier: Double, zoomRange: ClosedRange<Double>) {
    guard Self.isValidZoomRange(zoomRange) else { return }

    let startingScale = scale.isFinite && scale > 0 ? scale : 1
    let boundedScale = min(max(startingScale, zoomRange.lowerBound), zoomRange.upperBound)
    let steppedScale = boundedScale * multiplier
    scale = min(max(steppedScale, zoomRange.lowerBound), zoomRange.upperBound)
  }

  static func isValidZoomRange(_ range: ClosedRange<Double>) -> Bool {
    range.lowerBound.isFinite
    && range.upperBound.isFinite
    && range.lowerBound > 0
    && range.lowerBound <= range.upperBound
  }
}
