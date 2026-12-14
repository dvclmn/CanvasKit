//
//  TestPanGestureModifier.swift
//  Paperbark
//
//  Created by Dave Coleman on 24/6/2025.
//

private import CoreTools
import SwiftUI
private import ViewTools

struct SwipeGestureModifier: ViewModifier {
  let isEnabled: Bool
  let shouldReceive: (SwipeEvent) -> Bool
  let action: SwipeOutput

  func body(content: Content) -> some View {
    content
      .overlay {
        if isEnabled {
          SwipeGestureView { event in
            guard shouldReceive(event) else { return false }
            action(event)
            return true
          }
        }
      }
  }
}
extension View {
  /// Typically used for Pan, but useful for other swipe-y things too.
  func onSwipeGesture(
    isEnabled: Bool = true,
    shouldReceive: @escaping (SwipeEvent) -> Bool = { _ in true },
    perform action: @escaping SwipeOutput,
  ) -> some View {
    self.modifier(
      SwipeGestureModifier(
        isEnabled: isEnabled,
        shouldReceive: shouldReceive,
        action: action,
      )
    )
  }
}
