//
//  PointerDragConfigurationTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 31/8/2026.
//

import Testing
@testable import CanvasKit

@Suite
struct PointerDragConfigurationTests {

  @Test func hiddenSelectMarqueePreservesSelectionDragSemantics() throws {
    let tool = SelectTool(showsMarquee: false)
    let dragCapability = try #require(
      tool.inputCapabilities.first { $0.interactionKind == .drag }
    )

    #expect(tool.dragConfiguration.behaviour == .marquee(showsOverlay: false))
    #expect(!tool.dragConfiguration.behaviour.showsMarquee)
    #expect(dragCapability.intent == .select)
  }

  @Test func defaultMarqueeRequestsOverlay() {
    #expect(PointerDragConfiguration().behaviour.showsMarquee)
    #expect(SelectTool().dragConfiguration.behaviour.showsMarquee)
  }

  @Test func continuousDragDoesNotExposeMarqueePresentation() {
    #expect(!PointerDragConfiguration.continuous.behaviour.showsMarquee)
  }
}
