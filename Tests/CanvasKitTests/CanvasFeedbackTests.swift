//
//  CanvasFeedbackTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import SwiftUI
import Testing

@testable import CanvasKit

@MainActor
struct CanvasFeedbackTests {
  @Test func initialAppearanceAndDepartureFromTargetAreSilent() {
    var scenario = Scenario(scale: 1)
    #expect(!scenario.observe())
    #expect(!scenario.zoom(to: 1.02))
    #expect(scenario.zoom(to: 1))
  }

  @Test(arguments: [(0.9, 1.1), (1.1, 0.9)])
  func crossingsDoNotRequireAnExactTargetSample(scales: (Double, Double)) {
    var scenario = Scenario(scale: scales.0)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: scales.1))
    #expect(scenario.zoom(to: scales.0))
  }

  @Test func nearbyJitterIsSilentUntilTheZoomLeavesTheRearmBand() {
    var scenario = Scenario(scale: 0.9)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 0.998))
    #expect(!scenario.zoom(to: 1.002))
    #expect(!scenario.zoom(to: 0.997))
    #expect(!scenario.zoom(to: 0.98))
    #expect(scenario.zoom(to: 1))
  }

  @Test func coalescedMonotonicUpdatesStillCrossTheMilestone() {
    var scenario = Scenario(scale: 0.9)
    #expect(!scenario.observe())
    scenario.inputZoom(to: 1.001)
    scenario.inputZoom(to: 1.02)
    #expect(scenario.observe())
    #expect(!scenario.observe())
  }

  @Test func programmaticChangesAreSilentEvenWhileHoverIsActive() {
    var scenario = Scenario(scale: 0.9)
    #expect(!scenario.observe())
    scenario.handler.processInteraction(
      .hover(.init(x: 10, y: 10)), phase: .changed, modifiers: [], zoomRange: 0.2...10,
    )
    scenario.handler.currentTransform.scale = 1.1
    #expect(scenario.handler.canvasInteractionActivity.isActive)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 1))
    scenario.handler.currentTransform.scale = 0.9
    #expect(scenario.handler.latestFeedbackInput == nil)
    #expect(!scenario.observe())
  }

  @Test func cancelledInputIsSilentButFinalEndedInputCanTrigger() {
    var scenario = Scenario(scale: 0.9)
    #expect(!scenario.observe())
    scenario.inputZoom(to: 1.1, phase: .cancelled)
    #expect(!scenario.observe())
    scenario.inputZoom(to: 0.9, phase: .ended)
    #expect(!scenario.handler.canvasInteractionActivity.isActive)
    #expect(scenario.observe())
  }

  @Test func coalescedProgrammaticChangesCannotMasqueradeAsInputCrossings() {
    var scenario = Scenario(scale: 0.9)
    #expect(!scenario.observe())
    scenario.handler.currentTransform.scale = 1.1
    scenario.inputZoom(to: 1.11)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 0.9))
  }

  @Test func fitUsesPaddingAndRebasesAfterViewportResizing() {
    var scenario = Scenario(scale: 1.5, triggers: [.fit(padding: 40)])
    // 400×200 artwork inside an 800×600 viewport: (800 - 80) / 400 = 1.8.
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 1.8))
    scenario.viewport = .init(width: 880, height: 600)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 2))
  }

  @Test func unreachableAndInvalidTargetsAreSilent() {
    var scenario = Scenario(scale: 0.9, triggers: [
      .zoom(.nan), .zoom(0), .zoom(1, tolerance: -1), .zoom(20), .fit(padding: 400),
    ])
    #expect(!scenario.observe())
    #expect(!scenario.zoom(to: 1.1))
  }

  @Test func changedTargetDoesNotInheritAnOldLatch() {
    var scenario = Scenario(scale: 1)
    #expect(!scenario.observe())
    scenario.triggers = [.zoom(2)]
    #expect(!scenario.zoom(to: 1.5))
    #expect(scenario.zoom(to: 2))
  }

  @Test func customConditionsFireOnlyOnEntry() {
    var scenario = Scenario(scale: 0.9, triggers: [.when { $0.transform.scale >= 1 }])
    #expect(!scenario.observe())
    scenario.handler.currentTransform.scale = 1
    #expect(scenario.observe())
    scenario.handler.currentTransform.scale = 1.2
    #expect(!scenario.observe())
    scenario.handler.currentTransform.scale = 0.9
    #expect(!scenario.observe())
    scenario.handler.currentTransform.scale = 1.2
    #expect(scenario.observe())
  }

  @Test func toolChangesUseCommittedSelectionAndWorkWithoutTransformInput() {
    var scenario = Scenario(scale: 1, triggers: [.toolChange])
    #expect(!scenario.observe())
    scenario.handler.committedToolSelection = .init(id: .pan)
    #expect(scenario.observe())
    #expect(!scenario.observe())
  }

  @Test func disabledObserversDoNotReplayAndCoincidentTriggersShareOneDelivery() {
    var scenario = Scenario(scale: 0.9, triggers: [.zoom(1), .fit()])
    scenario.viewport = .init(width: 400, height: 200)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 1))
    #expect(!scenario.observe())
    scenario.isEnabled = false
    #expect(!scenario.zoom(to: 0.9))
    #expect(!scenario.zoom(to: 1))
    scenario.isEnabled = true
    #expect(!scenario.observe())
    #expect(!scenario.zoom(to: 0.9))
    #expect(scenario.zoom(to: 1))
  }

  @Test func missingContextAndResetStartANewSilentBaseline() {
    var scenario = Scenario(scale: 0.9)
    #expect(!scenario.observe())
    #expect(scenario.zoom(to: 1))
    #expect(!scenario.tracker.update(nil, triggers: scenario.triggers, isEnabled: true))
    #expect(!scenario.observe())
    scenario.tracker.reset()
    #expect(!scenario.observe())
  }
}

@MainActor
private struct Scenario {
  let handler: CanvasHandler
  var tracker = CanvasFeedbackTracker()
  var triggers: [CanvasFeedbackTrigger]
  var viewport = Size<ViewportSpace>(width: 800, height: 600)
  var isEnabled = true

  init(scale: Double, triggers: [CanvasFeedbackTrigger] = [.zoom(1)]) {
    handler = .init(toolConfiguration: .default, currentTransform: .init(scale: scale))
    self.triggers = triggers
  }

  mutating func observe() -> Bool {
    tracker.update(
      .init(
        transform: handler.currentTransform,
        canvasSize: .init(width: 400, height: 200),
        viewportSize: viewport,
        zoomRange: 0.2...10,
        toolSelection: handler.committedToolSelection,
        effectiveToolID: handler.effectiveTool.id,
        interactionActivity: handler.canvasInteractionActivity,
        input: handler.latestFeedbackInput,
        transformBaseline: handler.feedbackTransformBaseline,
      ),
      triggers: triggers,
      isEnabled: isEnabled,
    )
  }

  func inputZoom(to scale: Double, phase: InteractionPhase = .changed) {
    handler.processInteraction(.pinch(scale: scale), phase: phase, modifiers: [], zoomRange: 0.2...10)
  }

  mutating func zoom(to scale: Double) -> Bool {
    inputZoom(to: scale)
    return observe()
  }
}
