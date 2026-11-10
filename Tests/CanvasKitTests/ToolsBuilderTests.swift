//
//  ToolsBuilderTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 10/11/2026.
//

import SwiftUI
import Testing

@testable import CanvasKit

struct ToolsBuilderTests {
  @Test func builderKeepsDeclaredOrderAndDoesNotAddImplicitActions() {
    let configuration = Tools {
      ZoomTool()
      Divider()
      SelectTool()
      Spacer(minLength: 12)
      PanTool()
    }

    #expect(configuration.tools.map(\.id) == [.zoom, .select, .pan])
    #expect(configuration.defaultToolID == .zoom)
    #expect(configuration.paletteItems == [
      .tool(.zoom), .divider, .tool(.select), .spacer(minLength: 12), .tool(.pan),
    ])
    #expect(configuration.bindings == ToolBinding.defaultBindings())
  }

  @Test func repeatedToolReplacesBehaviourButKeepsFirstPosition() throws {
    let configuration = Tools {
      DefaultTools()
      Divider()
      SelectTool(showsMarquee: false)
      ResetZoomAndPan()
    }

    #expect(configuration.tools.map(\.id) == [.select, .pan, .zoom])
    #expect(configuration.paletteItems == [
      .tool(.select), .tool(.pan), .tool(.zoom), .divider, .action(.resetZoomAndPan),
    ])
    let select = try #require(configuration.registeredTool(for: .select) as? SelectTool)
    #expect(!select.showsMarquee)
  }

  @Test func bindingsAreNonvisualAndRespectExplicitPolicy() {
    let binding = ToolBinding(.init("s", modifiers: []), target: .select, mode: .sticky)
    let configuration = Tools(bindings: [], springLoadDelay: 0.3) {
      SelectTool()
      binding
    }
    let withDefaults = Tools {
      SelectTool()
      binding
    }

    #expect(configuration.bindings == [binding])
    #expect(configuration.activeBindings == [binding])
    #expect(configuration.paletteItems == [.tool(.select)])
    #expect(configuration.springLoadDelay == 0.3)
    #expect(withDefaults.bindings == ToolBinding.defaultBindings() + [binding])
  }

  @Test(arguments: [false, true])
  func conditionalGroupsAndLoopsPreserveOrder(includeNavigation: Bool) {
    let extraTools: [any CanvasTool] = [ZoomTool()]
    let configuration = Tools {
      if includeNavigation {
        navigationTools()
      } else {
        SelectTool()
      }
      for tool in extraTools {
        tool
      }
      if includeNavigation {
        ResetZoomAndPan()
      }
    }

    #expect(configuration.tools.map(\.id) == (includeNavigation ? [.pan, .zoom] : [.select, .zoom]))
    #expect(configuration.paletteItems.contains(.action(.resetZoomAndPan)) == includeNavigation)
  }

  @Test func pickerOmitsCommandsAndSpacingWithoutLeavingOrphanedDividers() {
    let configuration = Tools {
      Divider()
      ResetZoomAndPan()
      SelectTool()
      Divider()
      Spacer()
      ResetZoomAndPan()
      Divider()
      PanTool()
      Divider()
      ResetZoomAndPan()
    }

    #expect(configuration.pickerItems == [.tool(.select), .divider, .tool(.pan)])
    #expect(ToolConfiguration.default.pickerItems == [.tool(.select), .tool(.pan), .tool(.zoom)])
  }

  @Test func standardLayoutContinuesToFollowCatalogueMutations() {
    var configuration = ToolConfiguration.default
    configuration.moveTool(id: .zoom, to: 0)
    configuration.removeTool(id: .pan)

    #expect(configuration.paletteLayout == nil)
    #expect(configuration.paletteItems == [
      .tool(.zoom), .tool(.select), .divider, .action(.resetZoomAndPan),
    ])
    configuration.setTools([])
    #expect(configuration.paletteItems.isEmpty)
    #expect(!configuration.hasPaletteContent)
  }

  @Test func explicitLayoutFiltersMissingIDsAndRemainsIndependentOfRegistration() {
    var configuration = Tools {
      SelectTool()
      PanTool()
    }
    configuration.removeTool(id: .select)
    configuration.register(ZoomTool())

    #expect(configuration.paletteItems == [.tool(.pan)])
    #expect(configuration.containsTool(.zoom))

    configuration.paletteLayout = [.tool(.zoom), .divider, .tool(.pan), .tool(.zoom)]
    #expect(configuration.paletteItems == [.tool(.zoom), .divider, .tool(.pan)])

    configuration.paletteLayout = nil
    #expect(configuration.paletteItems == [
      .tool(.pan), .tool(.zoom), .divider, .action(.resetZoomAndPan),
    ])
  }

  @Test func actionsDoNotRequireASelectableTool() {
    let empty = Tools {}
    let decorationOnly = Tools {
      Divider()
      Spacer()
    }
    let actionOnly = Tools {
      ResetZoomAndPan()
    }

    #expect(empty.tools.isEmpty)
    #expect(!empty.hasPaletteContent)
    #expect(!decorationOnly.hasPaletteContent)
    #expect(actionOnly.tools.isEmpty)
    #expect(actionOnly.activeBindings.isEmpty)
    #expect(actionOnly.hasPaletteContent)
    #expect(actionOnly.pickerItems.isEmpty)
  }

  @ToolsBuilder
  private func navigationTools() -> ToolContent {
    PanTool()
  }
}
