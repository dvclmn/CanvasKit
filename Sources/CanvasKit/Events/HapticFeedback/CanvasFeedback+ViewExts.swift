//
//  CanvasFeedback+ViewExts.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import SwiftUI

extension View {
  /// Observes a feedback trigger on canvas content or a viewport overlay.
  ///
  /// Like `onCanvasTap`, place this inside `CanvasView`, not on its outside.
  /// Initial appearance is silent. SwiftUI may coalesce context updates; this
  /// callback is not a lossless stream of raw trackpad events.
  public func onCanvasFeedback(
    _ trigger: CanvasFeedbackTrigger,
    isEnabled: Bool = true,
    perform action: @escaping @MainActor (CanvasFeedbackContext) -> Void,
  ) -> ModifiedContent<Self, CanvasFeedbackModifier> {
    modifier(CanvasFeedbackModifier(triggers: [trigger], isEnabled: isEnabled, action: action))
  }

  /// Opts canvas content or a viewport overlay into macOS trackpad feedback.
  ///
  /// Defaults to 100% zoom and fit scale. Simultaneous matching triggers produce
  /// one tick per observed context update. Install once per canvas to avoid
  /// duplicate playback. The system selects a performer for the current device
  /// and user preferences; supported hardware is required to feel feedback.
  public func canvasHapticFeedback(
    _ triggers: [CanvasFeedbackTrigger] = [.zoom(1), .fit()],
    isEnabled: Bool = true,
    pattern: NSHapticFeedbackManager.FeedbackPattern = .alignment,
  ) -> ModifiedContent<Self, CanvasFeedbackModifier> {
    modifier(
      CanvasFeedbackModifier(triggers: triggers, isEnabled: isEnabled) { _ in
        NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .default)
      }
    )
  }
}
