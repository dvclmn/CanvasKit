//
//  CanvasInputResolverTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 2/5/2026.
//

import SwiftUI
import Testing

@testable import CanvasKit

struct CanvasInputResolverTests {

  @Test @MainActor func viewportPinchReversesOnFirstSampleAfterOvershoot() {
    let scenarios: [(samples: [Double], limit: Double, reversed: Double)] = [
      ([1.5, 2, 3, 2.99], 4, 4 * exp(-0.01 * log(4.0))),
      ([0.5, 0.3, 0.1, 0.11], 1, exp(0.01 * log(4.0))),
    ]
    for scenario in scenarios {
      let handler = CanvasHandler(toolConfiguration: nil)
      let transform = TestTransform(scale: 2).binding
      var events = ViewportPinchEventAccumulator()
      for (index, sample) in scenario.samples.enumerated() {
        guard let event = events.changed(magnification: sample) else {
          Issue.record("Expected a pinch event")
          return
        }
        handler.processViewportPinch(event, sensitivity: 0.5, modifiers: [], zoomRange: 1...4, transform: transform)
        let expected = index == scenario.samples.count - 1 ? scenario.reversed : scenario.limit
        #expect(isNear(transform.wrappedValue.scale, expected))
      }
      if let release = events.ended(magnification: 1) {
        handler.processViewportPinch(release, sensitivity: 0.5, modifiers: [], zoomRange: 1...4, transform: transform)
      }
      #expect(isNear(transform.wrappedValue.scale, scenario.reversed))
    }
  }

  @Test @MainActor func viewportPinchHonoursToolResolutionThroughRelease() {
    let point = Point<ViewportSpace>(x: 12, y: 18)
    let scenarios: [(PinchTool, Double, Point<ViewportSpace>?)] = [
      (.consumed, 2, nil),
      (.tap(point), 2, point),
      (.zoom, 4, nil),
      (.passthrough, 2 * sqrt(2), nil),
    ]
    for (tool, expectedScale, expectedTap) in scenarios {
      let handler = CanvasHandler(
        toolConfiguration: .init(tools: [tool], bindings: []),
      )
      let transform = TestTransform(scale: 2).binding
      for phase in [InteractionPhase.began, .changed, .ended] {
        handler.processViewportPinch(
          .init(magnification: 1.25, magnificationDelta: 1, phase: phase),
          sensitivity: 0.5, modifiers: [], zoomRange: 1...4, transform: transform,
        )
        #expect(isNear(transform.wrappedValue.scale, expectedScale))
        #expect(handler.pointer.tap?.location == expectedTap)
      }
      #expect(handler.canvasInteractionActivity == .none)
    }
  }

  @Test func pinchDefaultUsesProvidedScaleAsAbsoluteZoomLevel() {
    let context = InteractionContext(
      interaction: .pinch(scale: 2.2),
      phase: .changed,
      modifiers: [],
    )

    let adjustment = CanvasInputResolver.defaultResolution(
      for: context,
      currentTransform: CanvasTransform(scale: 2),
    )

    #expect(isNear(resolvedScale(from: adjustment), 2.2))
  }

  @Test func optionSwipeDefaultsToZoomAdjustment() {
    let context = InteractionContext(
      interaction: .swipe(delta: Size<ViewportSpace>(width: 0, height: 20)),
      phase: .changed,
      modifiers: [.option],
    )

    let adjustment = CanvasInputResolver.defaultResolution(
      for: context,
      currentTransform: CanvasTransform(scale: 2),
    )

    #expect(isNear(resolvedScale(from: adjustment), 2.2))
  }

  @Test func mostSpecificCapabilitySuppliesToolIntent() {
    let context = InteractionContext(
      interaction: marqueeInteraction,
      phase: .began,
      modifiers: [.option, .shift],
    )
    let resolver = CanvasInputResolver(
      context: context,
      effectiveTool: IntentRoutingTool(),
    )

    #expect(resolvedScale(from: resolver.resolve(transform: .identity)) == 3)
  }

  @Test func equalSpecificityPreservesCapabilityDeclarationOrder() throws {
    let context = InteractionContext(
      interaction: marqueeInteraction,
      phase: .began,
      modifiers: [.option],
    )
    let capabilities = [
      ToolCapability(interaction: .drag, intent: .pan, modifiers: [.option]),
      ToolCapability(interaction: .drag, intent: .zoom, modifiers: [.option]),
    ]

    let match = try #require(capabilities.bestMatch(for: context))
    #expect(match.intent == .pan)
  }

  @Test func missingRequiredModifiersLeavePointerDragUnresolved() {
    let context = InteractionContext(
      interaction: marqueeInteraction,
      phase: .began,
      modifiers: [],
    )
    let resolver = CanvasInputResolver(
      context: context,
      effectiveTool: OptionMarqueeTool(),
    )

    #expect(resolver.resolve(transform: .identity) == nil)
  }

  @Test func activeDragRetainsItsInitiallyResolvedIntent() {
    let handler = CanvasHandler(
      toolConfiguration: .init(tools: [IntentRoutingTool()], bindings: []),
    )

    _ = handler.processInteraction(
      marqueeInteraction,
      phase: .began,
      modifiers: [.option],
      zoomRange: Constants.zoomRange,
      transform: .constant(.identity),
    )
    #expect(handler.pointerStyleContext?.intent == .zoom)

    _ = handler.processInteraction(
      marqueeInteraction,
      phase: .changed,
      modifiers: [],
      zoomRange: Constants.zoomRange,
      transform: .constant(.identity),
    )
    #expect(handler.pointerStyleContext?.intent == .zoom)
  }
}

private let marqueeInteraction = Interaction.drag(
  .rect(
    from: .init(x: 10, y: 20),
    current: .init(x: 30, y: 40),
  )
)

private enum PinchTool: CanvasTool {
  case consumed, tap(Point<ViewportSpace>), zoom, passthrough

  var id: CanvasToolID { "test-pinch" }
  var name: String { "Pinch" }
  var icon: String { "magnifyingglass" }
  var inputCapabilities: [ToolCapability] { [.init(interaction: .pinch)] }
  var dragConfiguration: PointerDragConfiguration { .marquee }

  func resolvePointerStyle(context: InteractionContext) -> CanvasPointerStyle { .default }

  func resolveInteraction(context: InteractionContext, currentTransform: CanvasTransform) -> ToolResolution {
    switch self {
      case .consumed: .consumed
      case .tap(let point): .handled(.pointer(.tap(point)))
      case .zoom: .handled(.transform(.scale(6)))
      case .passthrough: .passthrough
    }
  }
}

private struct IntentRoutingTool: CanvasTool {
  let id: CanvasToolID = "intent-routing"
  let name = "Intent Routing"
  let icon = "arrow.triangle.branch"

  var dragConfiguration: PointerDragConfiguration { .marquee }
  var inputCapabilities: [ToolCapability] {
    [
      ToolCapability(interaction: .drag, intent: .pan),
      ToolCapability(interaction: .drag, intent: .zoom, modifiers: [.option]),
      ToolCapability(
        interaction: .drag,
        intent: .select,
        modifiers: [.option, .shift],
      ),
    ]
  }

  func resolvePointerStyle(context: InteractionContext) -> CanvasPointerStyle {
    .default
  }

  func resolveInteraction(
    context: InteractionContext,
    currentTransform: CanvasTransform,
  ) -> ToolResolution {
    let scale = switch context.intent {
      case .pan: 1.0
      case .zoom: 2.0
      case .select: 3.0
      default: 0.0
    }
    return .handled(.transform(.scale(scale)))
  }
}

private struct OptionMarqueeTool: CanvasTool {
  let id: CanvasToolID = "option-marquee"
  let name = "Option Marquee"
  let icon = "rectangle.dashed"

  var dragConfiguration: PointerDragConfiguration { .marquee }
  var inputCapabilities: [ToolCapability] {
    [ToolCapability(interaction: .drag, intent: .select, modifiers: [.option])]
  }

  func resolvePointerStyle(context: InteractionContext) -> CanvasPointerStyle {
    .default
  }

  func resolveInteraction(
    context: InteractionContext,
    currentTransform: CanvasTransform,
  ) -> ToolResolution {
    .consumed
  }
}

private func resolvedScale(from adjustment: InteractionAdjustment?) -> Double? {
  guard case .transform(.scale(let scale)) = adjustment else { return nil }
  return scale
}

private func isNear(
  _ actual: Double?,
  _ expected: Double,
  tolerance: Double = 0.0001,
) -> Bool {
  guard let actual else { return false }
  return abs(actual - expected) <= tolerance
}
