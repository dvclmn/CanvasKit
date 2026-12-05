//
//  CanvasFeedbackContext.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import SwiftUI

/// The canvas values available to feedback conditions and callbacks.
public struct CanvasFeedbackContext: Equatable, Sendable {

  public let transform: CanvasTransform
  public let canvasSize: Size<CanvasSpace>?

  /// The safe viewport, excluding any artwork extension beneath window chrome.
  public let viewportSize: Size<ViewportSpace>

  public let zoomRange: ClosedRange<Double>

  /// `nil` when the canvas has no configured tools.
  public let toolSelection: ToolSelection?

  /// Includes temporary overrides; defaults to Select without configured tools.
  public let effectiveToolID: CanvasToolID

  public let interactionActivity: CanvasInteractionActivity

  // Input provenance is separate from activity: hover can remain active during
  // programmatic updates, and a final zoom sample can arrive as a gesture ends.
  let input: CanvasFeedbackInput?

  /// The unrotated fit scale, using the same padding policy as ``ZoomOperation``.
  /// This does not imply that the artwork is centred, and is not range-clamped.
  public func fitScale(padding: CGFloat = 0) -> Double? {
    guard let canvasSize else { return nil }
    return ZoomOperation.fit.resolvedScale(
      canvasSize: canvasSize,
      in: viewportSize,
      padding: padding,
    )
  }
}

struct CanvasFeedbackInput: Equatable, Sendable {
  let sequence: UInt64
  let current: CanvasTransform

  // Keep the start of an uninterrupted run so coalesced input can still
  // cross a milestone without attributing an intervening external jump to it.
  let firstSequence: UInt64
  let start: CanvasTransform

  init(sequence: UInt64, previous: CanvasTransform, current: CanvasTransform, precedingInput: Self?) {
    self.sequence = sequence
    self.current = current
    if let precedingInput, precedingInput.current == previous {
      self.firstSequence = precedingInput.firstSequence
      self.start = precedingInput.start
    } else {
      self.firstSequence = sequence
      self.start = previous
    }
  }
}
