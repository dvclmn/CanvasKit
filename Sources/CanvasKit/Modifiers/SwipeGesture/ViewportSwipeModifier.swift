//
//  ViewportSwipeModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 14/12/2026.
//

import SwiftUI

private struct ViewportSwipeModifier: ViewModifier {
  let requiredModifiers: EventModifiers
  let isEnabled: Bool
  let action: SwipeOutput

  func body(content: Content) -> some View {
    content.onSwipeGesture(
      isEnabled: isEnabled,
      shouldReceive: { event in
        event.matches(requiredModifiers: requiredModifiers)
      },
      perform: action,
    )
  }
}

extension View {

  /// Responds to two-finger trackpad swipe events in the view's viewport.
  ///
  /// `requiredModifiers` is matched as a subset, so `.option` also matches
  /// Option-Shift. Events that do not match are passed up the responder chain.
  public func onViewportSwipe(
    requiredModifiers: EventModifiers = [],
    isEnabled: Bool = true,
    perform action: @escaping SwipeOutput,
  ) -> some View {
    self.modifier(
      ViewportSwipeModifier(
        requiredModifiers: requiredModifiers,
        isEnabled: isEnabled,
        action: action,
      )
    )
  }
}
