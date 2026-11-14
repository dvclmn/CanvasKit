//
//  CanvasFeedbackModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import AppKit
import SwiftUI

public struct CanvasFeedbackModifier: ViewModifier {
  @Environment(\.canvasFeedbackContext) private var context
  @State private var tracker = CanvasFeedbackTracker()

  let triggers: [CanvasFeedbackTrigger]
  let isEnabled: Bool
  let action: @MainActor (CanvasFeedbackContext) -> Void

  public func body(content: Content) -> some View {
    content
      .onChange(of: context, initial: true) { _, newValue in
        if tracker.update(newValue, triggers: triggers, isEnabled: isEnabled),
          let newValue
        {
          action(newValue)
        }
      }
      .onChange(of: isEnabled) {
        tracker.reset()
        _ = tracker.update(context, triggers: triggers, isEnabled: false)
      }
      .onDisappear { tracker.reset() }
  }
}
