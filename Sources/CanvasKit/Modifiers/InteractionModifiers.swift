//
//  InteractionModifiers.swift
//  CanvasKit
//
//  Created by Dave Coleman on 11/3/2026.
//

private import CoreTools
import SwiftUI
private import ViewTools

struct InteractionModifiers: ViewModifier {
  @Environment(CanvasHandler.self) private var store
  @Environment(\.modifierKeys) private var modifierKeys
  @Environment(\.zoomRange) private var zoomRange

  @Environment(\.zoomSensitivity) private var zoomSensitivity

  @Binding var transform: CanvasTransform

  func body(content: Content) -> some View {
    let dragConfiguration = store.effectiveTool.dragConfiguration

    content
      .onSwipeGesture(
        isEnabled: isEnabled(for: .swipe)
      ) { event in
        store.processViewportSwipe(
          event,
          zoomRange: zoomRange,
          transform: $transform,
        )
      }

      .modifier(ViewportPinchGestureModifier(isEnabled: true) { event, start in
        store.processViewportPinch(
          event,
          startLocation: start,
          sensitivity: zoomSensitivity,
          modifiers: modifiers,
          zoomRange: zoomRange,
          transform: $transform,
        )
      })

      .onContinuousHover(coordinateSpace: .named(ViewportSpace.viewport)) { phase in
        guard let location = phase.location else {
          store.endInteraction(
            .hover,
            phase: phase.interactionPhase,
            modifiers: modifiers,
          )
          return
        }
        store.processInteraction(
          .hover(location.viewportPoint),
          phase: phase.interactionPhase,
          modifiers: modifiers,
          zoomRange: zoomRange,
          transform: $transform,
        )
      }

      .onTapGesture(coordinateSpace: .named(ViewportSpace.viewport)) { location in
        guard isEnabled(for: .tap) else { return }
        store.processInteraction(
          .tap(location: location.viewportPoint),
          zoomFocus: location.viewportPoint,
          phase: .ended,
          modifiers: modifiers,
          zoomRange: zoomRange,
          transform: $transform,
        )
      }

      .modifier(PointerDragModifier(
        behaviour: dragConfiguration.behaviour,
        isEnabled: isEnabled(for: .drag),
//        showsMarquee: dragConfiguration.showsMarquee,
//        marqueeColour: .accentColor,
        coordinateSpace: .named(ViewportSpace.viewport),
        minimumDistance: dragConfiguration.minimumDistance,
      ) { payload, phase, start in

        guard let payload else {
          if phase.isTerminal {
            store.endInteraction(
              .drag,
              phase: phase,
              modifiers: modifiers,
            )
          }
          return
        }

        store.processInteraction(
          .drag(payload),
          zoomFocus: start,
          phase: phase,
          modifiers: modifiers,
          zoomRange: zoomRange,
          transform: $transform,
        )
      })
  }
}

extension InteractionModifiers {
  private var modifiers: EventModifiers {
    guard let modifierKeys else { return [] }
    return .init(from: modifierKeys)
  }

  private func isEnabled(
    for interaction: Interaction.Kind
  ) -> Bool {
    let isEnabled: Bool

    switch interaction {
      case .swipe, .pinch, .rotate, .hover:
        isEnabled = true

      case .tap, .drag:
        // Keep the recogniser installed for the tool's interaction kind.
        // CanvasHandler performs event-time modifier matching so a capability
        // can require modifiers without publishing unmatched pointer input.
        isEnabled = store.effectiveTool.inputCapabilities.contains { capability in
          capability.interactionKind == interaction
        }
    }
    return isEnabled
  }
}
