//
//  TransformStateUpdate.swift
//  CanvasKit
//
//  Created by Dave Coleman on 8/4/2026.
//

private import CoreTools
import SwiftUI
private import ViewTools

/// A single change to one part of ``TransformState``.
///
/// Transform adjustments are intentionally phrased as translation, scale, and
/// rotation rather than pan, zoom, and rotate so they can be produced by
/// gestures, pointer tools, or app-defined input.
public enum TransformStateUpdate: Sendable {

  /// Replaces the viewport offset. For relative pan, add the delta to the current translation.
  case translation(Size<ViewportSpace>)
  
  /// Replaces the zoom scale. For relative zoom, multiply the current scale by the factor.
  case scale(Double)
  
  /// Replaces the rotation angle.
  case rotation(Angle)
}

extension TransformStateUpdate {

  /// Creates a new state, based on the transform property that changed
  func updatedState(_ current: TransformState) -> TransformState {
    var new = current
    switch self {
      case .translation(let val): new.translation = val
      case .scale(let val): new.scale = val
      case .rotation(let val): new.rotation = val
    }
    return new
  }

  static func zoomAdjustment(
    for transform: TransformState,
    by factor: CGFloat,
  ) -> Self {
    let new = transform.scale * factor
    return .scale(new)
  }

  static func panAdjustment(
    for transform: TransformState,
    delta: Size<ViewportSpace>,
  ) -> Self {
    let new = transform.translation + delta
    return .translation(new)
  }

  static func swipeAdjustment(
    for transform: TransformState,
    delta: Size<ViewportSpace>,
    modifiers: EventModifiers,
  ) -> TransformStateUpdate {

    // If Option is held during a swipe, it is interpreted as zoom, not pan.
    guard modifiers.contains(.option) else {
      return .panAdjustment(for: transform, delta: delta)
    }

    // Each point contributes up to 0.5% zoom change at sensitivity = 1.0.
    let factor = ZoomComputation.factorFromDelta(
      CGSize(width: 0, height: delta.cgSize.height),
      weights: .vertical,
    )
    return .zoomAdjustment(for: transform, by: factor)
  }
}

extension TransformStateUpdate: CustomStringConvertible {
  public var description: String {
    switch self {
      case .translation(let size): "Translation: \(size)"
      case .scale(let double): "Scale: \(double)"
      case .rotation(let angle): "Rotation: \(angle)"
    }
  }
}
