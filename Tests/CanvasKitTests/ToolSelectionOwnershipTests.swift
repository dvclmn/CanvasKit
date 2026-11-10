//
//  ToolSelectionOwnershipTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 20/8/2026.
//

import SwiftUI
import Testing

@testable import CanvasKit

struct ToolSelectionOwnershipTests {

  @Test func externalSelectionSeedsCommittedTool() throws {
    let handler = CanvasHandler(
      toolConfiguration: .default,
      toolSelection: .init(id: .zoom),
    )
    let tools = try #require(handler.toolHandler)

    #expect(handler.committedToolSelection.committedToolID == .zoom)
    #expect(tools.committedToolID == .zoom)
    #expect(tools.effectiveToolID == .zoom)
  }

  @Test func invalidExternalSelectionNormalisesToConfigurationDefault() {
    let configuration = ToolConfiguration(
      tools: [PanTool(), SelectTool()],
      bindings: [],
    )
    let handler = CanvasHandler(
      toolConfiguration: configuration,
      toolSelection: .init(id: "missing"),
    )

    #expect(handler.committedToolSelection.committedToolID == .pan)
  }

  @Test func canvasCommitUpdatesTheSynchronisedSelectionValue() throws {
    let handler = CanvasHandler(
      toolConfiguration: .default,
      toolSelection: .init(id: .select),
    )
    let tools = try #require(handler.toolHandler)

    tools.setCommittedTool(id: .pan)

    #expect(handler.committedToolSelection.committedToolID == .pan)
  }

  @Test func parentChangeUpdatesCommittedAndEffectiveTool() throws {
    let handler = CanvasHandler(
      toolConfiguration: .default,
      toolSelection: .init(id: .select),
    )
    let tools = try #require(handler.toolHandler)

    handler.committedToolSelection = .init(id: .zoom)

    #expect(tools.committedToolID == .zoom)
    #expect(tools.effectiveToolID == .zoom)
  }

  @Test func invalidParentChangeRepairsCommittedSelection() throws {
    let handler = CanvasHandler(
      toolConfiguration: .default,
      toolSelection: .init(id: .zoom),
    )
    let tools = try #require(handler.toolHandler)

    handler.committedToolSelection = .init(id: "missing")

    #expect(handler.committedToolSelection.committedToolID == .select)
    #expect(tools.effectiveToolID == .select)
  }

  @Test func transientOverrideNeverRewritesCommittedSelection() throws {
    let handler = CanvasHandler(
      toolConfiguration: .default,
      toolSelection: .init(id: .select),
    )
    let tools = try #require(handler.toolHandler)

    tools.handleKeyDown(.space)

    #expect(tools.effectiveToolID == .pan)
    #expect(handler.committedToolSelection.committedToolID == .select)

    tools.handleKeyUp(.space)

    #expect(tools.effectiveToolID == .select)
    #expect(handler.committedToolSelection.committedToolID == .select)
  }

  @Test func parentChangeDuringOverrideIsRevealedOnRelease() throws {
    let handler = CanvasHandler(
      toolConfiguration: .default,
      toolSelection: .init(id: .select),
    )
    let tools = try #require(handler.toolHandler)

    tools.handleKeyDown(.space)
    handler.committedToolSelection = .init(id: .zoom)

    #expect(handler.committedToolSelection.committedToolID == .zoom)
    #expect(tools.effectiveToolID == .pan)

    tools.handleKeyUp(.space)

    #expect(tools.effectiveToolID == .zoom)
    #expect(handler.committedToolSelection.committedToolID == .zoom)
  }

  @Test func omittedSelectionUsesCatalogueOrder() throws {
    let configuration = ToolConfiguration(tools: [PanTool(), SelectTool()], bindings: [])
    let handler = CanvasHandler(toolConfiguration: configuration)
    let tools = try #require(handler.toolHandler)

    #expect(tools.selection == ToolSelection(id: .pan))
    #expect(tools.effectiveToolID == .pan)
    #expect(handler.hasTools)
  }

  @Test func explicitSelectionTakesPrecedenceOverCatalogueOrder() throws {
    let configuration = ToolConfiguration(tools: [PanTool(), SelectTool()], bindings: [])
    let handler = CanvasHandler(toolConfiguration: configuration, toolSelection: .default)
    let tools = try #require(handler.toolHandler)

    #expect(tools.selection == .default)
    #expect(tools.effectiveToolID == .select)
  }

  @Test func absentConfigurationUsesFallbackWithoutCreatingToolRuntime() {
    let handler = CanvasHandler(toolConfiguration: nil, toolSelection: .init(id: .zoom))

    #expect(handler.toolHandler == nil)
    #expect(!handler.hasTools)
    #expect(!handler.hasToolPaletteContent)
    #expect(handler.effectiveTool.id == .select)
    #expect(handler.committedToolSelection == .default)

    handler.committedToolSelection = .init(id: .pan)

    #expect(handler.committedToolSelection == .default)
    #expect(handler.toolHandler == nil)
  }

  @Test func emptyCatalogueRepairsInitialAndLaterSelectionToFallback() throws {
    let handler = CanvasHandler(
      toolConfiguration: .init(tools: [], bindings: ToolBinding.defaultBindings()),
      toolSelection: .init(id: .zoom),
    )
    let tools = try #require(handler.toolHandler)

    #expect(!handler.hasTools)
    #expect(!handler.hasToolPaletteContent)
    #expect(tools.selection == .default)
    #expect(tools.committedTool == nil)
    #expect(tools.effectiveToolID == .select)
    #expect(tools.keysToWatch.isEmpty)

    handler.committedToolSelection = .init(id: .pan)
    tools.handleKeyDown(.space)

    #expect(tools.selection == .default)
    #expect(tools.effectiveToolID == .select)
    #expect(tools.overrides.isEmpty)
  }

  @Test func toolHandlerWithoutExplicitSelectionUsesCatalogueDefault() {
    let tools = ToolHandler(configuration: .init(tools: [ZoomTool(), SelectTool()]))

    #expect(tools.selection == ToolSelection(id: .zoom))
    #expect(tools.effectiveToolID == .zoom)
  }

  @Test func actionOnlyPalettePreservesFallbackSelectionWithoutToolShortcuts() throws {
    let handler = CanvasHandler(
      toolConfiguration: Tools {
        ResetZoomAndPan()
      }
    )
    let tools = try #require(handler.toolHandler)

    #expect(handler.hasToolPaletteContent)
    #expect(!handler.hasTools)
    #expect(handler.committedToolSelection == .default)
    #expect(handler.effectiveTool.id == .select)
    #expect(tools.keysToWatch.isEmpty)
  }

}
