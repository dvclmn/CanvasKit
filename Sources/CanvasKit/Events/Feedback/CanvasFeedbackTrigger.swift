//
//  CanvasFeedbackTrigger.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import Foundation

/// A condition shared by canvas feedback callbacks and trackpad haptics.
public struct CanvasFeedbackTrigger {
  enum Kind {
    case zoom(Double, tolerance: Double)
    case fit(padding: CGFloat, tolerance: Double)
    case toolChange
    case condition(@MainActor (CanvasFeedbackContext) -> Bool)
  }

  let kind: Kind

  /// Fires on reaching or crossing a zoom level through CanvasKit input.
  ///
  /// `tolerance` is relative to the target (0.005 means 0.5%). Feedback rearms
  /// after leaving twice that distance, preventing repeated ticks near a target.
  /// Invalid targets or tolerances, and targets outside the zoom range, are silent.
  public static func zoom(_ scale: Double, tolerance: Double = 0.005) -> Self {
    .init(kind: .zoom(scale, tolerance: tolerance))
  }

  /// Fires when input reaches or crosses the unrotated fit zoom level.
  ///
  /// Supply the same per-edge padding as your Fit to View command. Changes to
  /// geometry alone are silent. Translation is deliberately not considered.
  public static func fit(padding: CGFloat = 0, tolerance: Double = 0.005) -> Self {
    .init(kind: .fit(padding: padding, tolerance: tolerance))
  }

  /// Fires when an existing committed tool selection changes, including changes
  /// from a parent binding. Temporary key-held overrides do not trigger it.
  public static var toolChange: Self { .init(kind: .toolChange) }

  /// Fires when a condition changes from false to true as canvas context changes.
  ///
  /// The initial value is silent. This can observe programmatic changes too;
  /// include an interaction-activity check if your condition requires user input.
  /// Captured app state alone does not cause re-evaluation.
  public static func when(
    _ condition: @escaping @MainActor (CanvasFeedbackContext) -> Bool
  ) -> Self {
    .init(kind: .condition(condition))
  }
}

extension CanvasFeedbackTrigger {
  public static var actualSize: CanvasFeedbackTrigger { .zoom(1) }
}
