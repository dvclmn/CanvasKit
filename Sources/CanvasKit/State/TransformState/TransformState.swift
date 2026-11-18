//
//  CanvasTransformState.swift
//  CanvasKit
//
//  Created by Dave Coleman on 1/3/2026.
//

import SwiftUI

public struct TransformState: Sendable, Equatable {
  public var translation: Size<ViewportSpace>

  /// The raw scale. Use ``zoomIn(by:zoomRange:)`` or
  /// ``zoomOut(by:zoomRange:)`` for bounded zoom steps.
  public var scale: Double
  public var rotation: Angle

  public init(
    translation: Size<ViewportSpace> = .zero,
    scale: Double = 1.0,
    rotation: Angle = .zero,
  ) {
    self.translation = translation
    self.scale = scale
    self.rotation = rotation
  }

  public static var identity: Self { .init() }
}

extension TransformState {
  public mutating func reset() { self = Self.identity }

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

  private static func isValidZoomRange(_ range: ClosedRange<Double>) -> Bool {
    range.lowerBound.isFinite
      && range.upperBound.isFinite
      && range.lowerBound > 0
      && range.lowerBound <= range.upperBound
  }

  /// Resolves a programmatic zoom operation into a reset transform.
  ///
  /// The result deliberately has zero translation and rotation. It is suited
  /// to explicit commands such as Fit to View, not to incrementally changing
  /// the scale of an existing transform.
  ///
  /// The caller owns when to apply the result and supplies its zoom-range and
  /// padding policy.
  public static func resolved(
    _ operation: ZoomOperation,
    canvasSize: Size<CanvasSpace>,
    in viewportSize: Size<ViewportSpace>,
    padding: CGFloat = 0,
    zoomRange: ClosedRange<Double>,
  ) -> Self? {
    guard isValidZoomRange(zoomRange),
      let scale = operation.resolvedScale(
        canvasSize: canvasSize,
        in: viewportSize,
        padding: padding,
      )
    else { return nil }

    return .init(scale: min(max(scale, zoomRange.lowerBound), zoomRange.upperBound))
  }

  /// Resolves a fit-to-view transform with zero translation and rotation.
  ///
  /// This convenience wrapper is equivalent to calling
  /// ``resolved(_:canvasSize:in:padding:zoomRange:)`` with ``ZoomOperation/fit``.
  public static func fitted(
    canvasSize: Size<CanvasSpace>,
    in viewportSize: Size<ViewportSpace>,
    padding: CGFloat = 0,
    zoomRange: ClosedRange<Double>,
  ) -> Self? {
    resolved(
      .fit,
      canvasSize: canvasSize,
      in: viewportSize,
      padding: padding,
      zoomRange: zoomRange,
    )
  }
}

extension TransformState: CustomStringConvertible {
  public var description: String {
    """
    Translation: \(translation.cgSize)
    Scale: \(scale)
    Rotation (Degrees): \(rotation.degrees)
    """
  }
}
