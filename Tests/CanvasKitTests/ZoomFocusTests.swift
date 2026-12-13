//
//  ZoomFocusTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 13/12/2026.
//

import SwiftUI
import Testing

@testable import CanvasKit

@MainActor
struct ZoomFocusTests {
  private let centre = Point<ViewportSpace>(x: 150, y: 90)
  private let focus = Point<ViewportSpace>(x: 230, y: 50)

  @Test func optionSwipeKeepsItsFirstLocationUntilRelease() {
    let handler = CanvasHandler(toolConfiguration: nil)
    handler.artworkLayoutCentre = centre
    let model = TestTransform(scale: 1)

    func swipe(_ phase: InteractionPhase, at location: Point<ViewportSpace>, height: CGFloat) {
      handler.processViewportSwipe(
        .init(delta: .init(width: 0, height: height), location: location, phase: phase, modifiers: .option),
        zoomRange: Constants.zoomRange,
        transform: model.binding,
      )
    }

    swipe(.began, at: focus, height: 0)
    swipe(.changed, at: centre, height: 200)
    swipe(.ended, at: centre, height: 0)
    #expect(model.value.scale == 2)
    #expect(model.value.translation == .init(width: -80, height: 40))

    swipe(.none, at: centre, height: -100)
    #expect(model.value.scale == 1)
    #expect(model.value.translation == .init(width: -40, height: 20))
  }

  @Test func zoomDragUsesMouseDownAcrossSamplesAfterPanAndRotation() {
    let handler = CanvasHandler(toolConfiguration: .default, toolSelection: .init(id: .zoom))
    handler.artworkLayoutCentre = centre
    let model = TestTransform(scale: 2)
    model.value.translation = .init(width: 20, height: 10)
    model.value.rotation = .degrees(30)

    for phase in [InteractionPhase.began, .changed] {
      handler.processInteraction(
        .drag(.delta(.init(width: 0, height: -100), location: phase == .began ? centre : .zero)),
        zoomFocus: focus,
        phase: phase,
        modifiers: [],
        zoomRange: Constants.zoomRange,
        transform: model.binding,
      )
    }

    #expect(model.value.scale == 4.5)
    #expect(model.value.translation == .init(width: -55, height: 72.5))
    #expect(model.value.rotation == .degrees(30))
  }

  @Test func pinchDiscardsOvershootWithoutMovingFocus() {
    let handler = CanvasHandler(toolConfiguration: nil)
    handler.artworkLayoutCentre = centre
    let model = TestTransform(scale: 1)

    func pinch(_ magnification: Double, phase: InteractionPhase) {
      handler.processViewportPinch(
        .init(magnification: magnification, magnificationDelta: 1, phase: phase),
        startLocation: focus,
        sensitivity: 0.5,
        modifiers: [],
        zoomRange: 0.5...2,
        transform: model.binding,
      )
    }

    pinch(2, phase: .began)
    pinch(3, phase: .changed)
    #expect(model.value.scale == 2)
    #expect(model.value.translation == .init(width: -80, height: 40))
    pinch(2.75, phase: .changed)
    #expect(model.value.scale < 2)
    #expect(abs(model.value.translation.width + 80 * (model.value.scale - 1)) < 1e-9)
    #expect(abs(model.value.translation.height - 40 * (model.value.scale - 1)) < 1e-9)
  }

  @Test func optionClickUsesVisibleScaleWhenRawScaleExceedsRange() {
    let handler = CanvasHandler(toolConfiguration: .default, toolSelection: .init(id: .zoom))
    handler.artworkLayoutCentre = centre
    let model = TestTransform(scale: 8)
    handler.processInteraction(
      .tap(location: focus),
      zoomFocus: focus,
      phase: .ended,
      modifiers: .option,
      zoomRange: 0.5...2,
      transform: model.binding,
    )
    #expect(model.value.scale == 1.6)
    #expect(abs(model.value.translation.width - 16) < 1e-9)
    #expect(abs(model.value.translation.height + 8) < 1e-9)
  }
}
