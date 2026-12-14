//
//  DragGestureState.swift
//  CanvasKit
//
//  Created by Dave Coleman on 14/1/2026.
//

import SwiftUI

/// Internal state machine for ``PointerDragModifier``.
///
/// Handles both ``PointerDragBehaviour/marquee(showsOverlay:)`` and ``PointerDragBehaviour/continuous(axes:)`` modes:
///
/// ## Continuous
/// Produces frame-to-frame deltas, the difference in
/// `DragGesture.Value.translation` between successive `onChanged` calls.
///
/// ## Marquee
/// Returns a `.rect` from `startLocation` to `location` using
/// values directly from `DragGesture.Value`. All state is cleared on end.
struct DragGestureState {

  var behaviour: PointerDragBehaviour

  /// For continuous mode: the previous `DragGesture.Value.translation`,
  /// used to compute the frame-to-frame delta. `nil` on first frame.
  private var previousTranslation: CGSize?

  /// Whether this state has accepted at least one update for the current drag.
  private(set) var isActive = false

  /// Sets a default of `marquee` as the pointer drag behaviour
  init(
    behaviour: PointerDragBehaviour = .marquee
  ) {
    self.behaviour = behaviour
  }
}

extension DragGestureState {

  /// Processes a drag gesture value and returns the payload for this frame.
  mutating func update(
    _ gestureValue: DragGesture.Value
  ) -> PointerDragPayload? {

    isActive = true

    switch behaviour {
      case .marquee(_):
        return .rect(
          from: .init(fromPoint: gestureValue.startLocation),
          current: .init(fromPoint: gestureValue.location),
        )

      case .continuous(let axes):
        let prev = previousTranslation ?? .zero
        let rawDelta = CGSize(
          width: gestureValue.translation.width - prev.width,
          height: gestureValue.translation.height - prev.height,
        )
        let constrained = applyAxis(axes, delta: rawDelta)
        previousTranslation = gestureValue.translation

        let size = Size<ViewportSpace>(fromCGSize: constrained)
        let location = Point<ViewportSpace>(fromPoint: gestureValue.location)
        return .delta(size, location: location)
    }
  }

  /// Clears per-gesture tracking state. Called from `DragGesture.onEnded`.
  mutating func end() {
    previousTranslation = nil
    isActive = false
  }

  /// Zeroes out movement on locked axes.
  private func applyAxis(_ axes: Axis.Set, delta: CGSize) -> CGSize {
    switch axes {
      case .horizontal: CGSize(width: delta.width, height: 0)
      case .vertical: CGSize(width: 0, height: delta.height)
      default: delta
    }
  }
}
