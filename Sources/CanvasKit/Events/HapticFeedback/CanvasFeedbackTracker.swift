//
//  CanvasFeedbackTracker.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import Foundation

/// Value state kept separately by each observer; never plays haptics itself.
struct CanvasFeedbackTracker {
  private var previous: CanvasFeedbackContext?
  private struct ZoomLatch {
    let target: Double
    let tolerance: Double
    var isLatched: Bool
  }
  private var zoomLatches: [Int: ZoomLatch] = [:]

  mutating func reset() { self = .init() }

  @MainActor
  mutating func update(
    _ context: CanvasFeedbackContext?,
    triggers: [CanvasFeedbackTrigger],
    isEnabled: Bool,
  ) -> Bool {
    guard let context else {
      reset()
      return false
    }
    defer { previous = context }

    var shouldFire = false
    for (index, trigger) in triggers.enumerated() {
      let matches: Bool
      switch trigger.kind {
        case .zoom(let scale, let tolerance):
          matches = updateZoom(scale, tolerance: tolerance, index: index, context: context)

        case .fit(let padding, let tolerance):
          matches = updateZoom(
            context.fitScale(padding: padding),
            tolerance: tolerance,
            index: index,
            context: context,
            geometryChanged: previous?.canvasSize != context.canvasSize
              || previous?.viewportSize != context.viewportSize
              || previous?.transform.rotation != context.transform.rotation,
          )

        case .toolChange:
          zoomLatches[index] = nil
          matches = previous?.toolSelection != nil && context.toolSelection != nil
            && previous?.toolSelection != context.toolSelection

        case .condition(let condition):
          zoomLatches[index] = nil
          matches = previous.map { !condition($0) && condition(context) } ?? false
      }
      // Evaluate every trigger even when another one already matched, so each
      // latch stays current. The playback modifier emits at most one tick.
      shouldFire = shouldFire || matches
    }
    zoomLatches = zoomLatches.filter { $0.key < triggers.count }
    return isEnabled && shouldFire
  }

  private mutating func updateZoom(
    _ target: Double?,
    tolerance: Double,
    index: Int,
    context: CanvasFeedbackContext,
    geometryChanged: Bool = false,
  ) -> Bool {
    guard let target, target.isFinite, target > 0,
      tolerance.isFinite, tolerance >= 0, tolerance < 1,
      context.zoomRange.contains(target)
    else {
      zoomLatches[index] = nil
      return false
    }

    let scale = context.transform.effectiveScale(in: context.zoomRange)
    let distance = abs(scale / target - 1)
    let isNear = distance <= tolerance
    let latch = zoomLatches[index]
    let targetChanged = latch.map { $0.target != target || $0.tolerance != tolerance } ?? false
    guard let previous, !geometryChanged,
      !targetChanged,
      previous.zoomRange == context.zoomRange,
      let input = context.input,
      input.sequence != previous.input?.sequence,
      input.current == context.transform
    else {
      // A layout, configuration or external transform change establishes a
      // baseline. Unrelated context changes must preserve an existing latch.
      if previous == nil || geometryChanged || targetChanged || context.input == nil
        || previous?.zoomRange != context.zoomRange
        || previous?.transform != context.transform
      {
        zoomLatches[index] = .init(target: target, tolerance: tolerance, isLatched: isNear)
      }
      return false
    }

    // Compare observed samples, so coalescing several monotonic input updates
    // does not lose a crossing that preceded the most recent raw input sample.
    let start: CanvasTransform
    if let observed = previous.input, observed.firstSequence == input.firstSequence {
      start = observed.current
    } else {
      start = input.start
    }
    let previousScale = start.effectiveScale(in: context.zoomRange)
    let startedNear = abs(previousScale / target - 1) <= tolerance
    let wasLatched = start == previous.transform ? (latch?.isLatched ?? startedNear) : startedNear
    let crossed = (previousScale < target && scale >= target)
      || (previousScale > target && scale <= target)
    let shouldFire = previousScale != scale && !wasLatched && (isNear || crossed)
    // A large step can cross and leave the band in one sample. It should be
    // ready for a genuine reverse crossing on the next sample.
    zoomLatches[index] = .init(
      target: target,
      tolerance: tolerance,
      isLatched: (wasLatched || shouldFire) && distance <= tolerance * 2,
    )
    return shouldFire
  }
}
