//
//  PointerDragModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 14/1/2026.
//

private import CoreTools
import SwiftUI
private import ViewTools

/// Callback receiving the drag payload and interaction phase.
public typealias DragEventUpdate = (PointerDragPayload?, InteractionPhase) -> Void

/// A SwiftUI modifier that handles pointer drag gestures, producing either
/// frame-to-frame deltas (continuous mode) or anchor-to-current rects
/// (marquee mode) via an event callback.
///
/// This modifier uses **event-callback mode only** — it does not write to
/// external bindings. The callback is the sole output channel, allowing
/// consumers (e.g. CanvasKit's tool pipeline) to intercept, transform,
/// or discard drag values before they reach state.
///
/// ## Continuous mode
/// Each callback delivers a frame-to-frame delta. External state changes
/// (e.g. swipe pan changing the translation) between drags are transparent
/// because deltas are always relative, never absolute.
///
/// ## Marquee mode
/// Each callback delivers the rect from drag origin to current pointer. The
/// optional marquee overlay is presentation only and does not affect delivery.
/// State is cleared on gesture end.
struct PointerDragModifier: ViewModifier {
  @Environment(\.dragMarqueeColour) private var marqueeColour
  @State private var dragState = DragGestureState()

  /// Local marquee rect for the overlay — only populated in marquee mode.
  @State private var marqueeRect: Rect<ViewportSpace>?

  /// The drag mode passed from the parent.
  ///
  /// Stored as a `let` so SwiftUI refreshes it on every re-render, allowing
  /// `onChange(of: behaviour)` to detect tool switches.
  let behaviour: PointerDragBehaviour
  let isEnabled: Bool
  //  let showsMarquee: Bool
  //  let marqueeColour: Color
  let coordinateSpace: CoordinateSpace
  let minimumDistance: CGFloat
  let didUpdatePayload: (PointerDragPayload?, InteractionPhase, Point<ViewportSpace>?) -> Void

  func body(content: Content) -> some View {
    content
      // Once the drag reaches its minimum distance, let it take precedence
      // over gestures already attached to the content, including canvas taps.
      .highPriorityGesture(dragGesture, isEnabled: isEnabled)

      .modifier(
        DrawMarqueeModifier(
          rect: marqueeRect?.cgRect,
          colour: marqueeColour ?? .accentColor,
          isEnabled: showsMarquee,
        )
      )
      //      .drawMarqueeRect(
      //        marqueeRect?.cgRect,
      //        colour: marqueeColour,
      //        isEnabled: behaviour.isMarquee && showsMarquee,
      //      )
      .onChange(of: behaviour, initial: true) { _, newValue in
        cancelActiveDrag()
        // Update `DragGestureState` so it has the right behaviour.
        dragState.behaviour = newValue
      }
      .onChange(of: isEnabled, initial: true) { _, isEnabled in
        if !isEnabled {
          cancelActiveDrag()
        }
      }
      .onChange(of: showsMarquee, initial: true) { _, showsMarquee in
        if !showsMarquee {
          marqueeRect = nil
        }
      }
      .onDisappear {
        cancelActiveDrag()
      }
  }
}

extension PointerDragModifier {

  private var showsMarquee: Bool {
    behaviour.isMarquee && marqueeColour != nil
    //    marqueeColour != nil
  }

  private var dragGesture: some Gesture {
    DragGesture(
      minimumDistance: minimumDistance,
      coordinateSpace: coordinateSpace,
    )
    .onChanged { gestureValue in
      let phase: InteractionPhase = dragState.isActive ? .changed : .began
      let payload = dragState.update(gestureValue)
      if showsMarquee, case .rect(let from, let current) = payload {
        marqueeRect = Rect<ViewportSpace>(from: from, to: current)
      }
      didUpdatePayload(payload, phase, gestureValue.startLocation.viewportPoint)
    }
    .onEnded { gestureValue in
      guard dragState.isActive else { return }
      let payload = dragState.update(gestureValue)
      didUpdatePayload(payload, .ended, gestureValue.startLocation.viewportPoint)
      dragState.end()
      marqueeRect = nil
    }
  }

  /// Cancels an active drag when CanvasKit invalidates its recogniser through
  /// a tool-behaviour change, disablement, or view disappearance.
  private func cancelActiveDrag() {
    guard dragState.isActive else { return }
    dragState.end()
    marqueeRect = nil
    didUpdatePayload(nil, .cancelled, nil)
  }
}
