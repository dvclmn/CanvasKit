//
//  PanGestureNSView.swift
//  Paperbark
//
//  Created by Dave Coleman on 24/6/2025.
//

import AppKit
import SwiftUI
private import ViewTools
private import CoreTools

/// Captures AppKit scroll-wheel events as CanvasKit swipe gestures.
class SwipeTrackingNSView: NSView {
  // Match SwiftUI's top-left viewport origin when converting window locations.
  override var isFlipped: Bool { true }

  var onSwipeGesture: SwipeHandler?

  override func scrollWheel(with event: NSEvent) {
    let locationInView = convert(event.locationInWindow, from: nil)
    let delta = CGSize(width: event.scrollingDeltaX, height: event.scrollingDeltaY)
    let phase = InteractionPhase(from: event.phase)
    let modifiers = EventModifiers(from: event.modifierFlags)

    let eventData = SwipeEvent(
      delta: delta.viewportSize,
      location: locationInView.viewportPoint,
      phase: phase,
      modifiers: modifiers,
    )

    guard onSwipeGesture?(eventData) == true else {
      super.scrollWheel(with: event)
      return
    }
  }
}
