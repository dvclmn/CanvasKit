//
//  TransformState+Zoom.swift
//  CanvasKit
//
//  Created by Dave Coleman on 19/11/2026.
//

extension TransformState {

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
