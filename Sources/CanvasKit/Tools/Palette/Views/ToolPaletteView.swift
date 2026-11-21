//
//  CanvasToolPalette.swift
//  CanvasKit
//
//  Created by Dave Coleman on 24/4/2026.
//

import SwiftUI
private import ViewTools

struct CanvasToolPalette: View {
  @Environment(CanvasHandler.self) private var store
  @Environment(\.toolPaletteConfiguration) private var configuration
  @Environment(\.disabledPaletteTools) private var disabledTools

  var body: some View {

    VStack(spacing: 0) {

      if let toolHandler = store.toolHandler {
        ForEach(Array(toolHandler.configuration.paletteItems.enumerated()), id: \.offset) { _, item in
          switch item {
            case .tool(let id):
              if let tool = toolHandler.registeredTool(for: id) {
                ToolButton(tool, handler: toolHandler)
              }
            case .divider: Divider().padding(.vertical, 4)
            case .spacer(let minLength): Spacer(minLength: minLength)
            case .action(let action): ActionButton(action)
          }
        }
      }

    }  // END main vstack

    .padding(.vertical, configuration.paddingH)
    .padding(.horizontal, configuration.paddingH)
    .frame(width: configuration.width)
    .glassEffectCompatible(configuration.glass, in: .capsule)

    // Padding separating tools from the edge of the app window
    .padding()
    .font(.title2)
  }
}

extension CanvasToolPalette {

  private func toolDisplayName(_ tool: any CanvasTool) -> String {
    let shortcut = store.toolHandler?.shortcut(for: tool.id)
    let shortcutString = shortcut?.displayString(
      keyStyle: .symbolLiteral,
      modifierStyle: .symbolLiteral,
    )

    return shortcutString.map {
      tool.name + " (\($0))"
    } ?? tool.name

  }

  @ViewBuilder
  private func ToolButton(
    _ tool: any CanvasTool,
    handler: ToolHandler,
  ) -> some View {
    let isActive = handler.isActive(id: tool.id)
    ToolPaletteButton(
      tool.name,
      systemImage: tool.icon,
      isSelected: isActive,
    ) {
      handler.setCommittedTool(id: tool.id)
    }
    .disabled(disabledTools.contains(tool.id))
    .help(toolDisplayName(tool))
  }

  @ViewBuilder
  private func ActionButton(_ action: ToolPaletteAction) -> some View {
    switch action {
      case .resetZoomAndPan:

        ToolPaletteButton(
          "Re-centre artwork",
          systemImage: "viewfinder",
        ) {
          store.currentTransform.scale = 1.0
          store.currentTransform.translation = .zero
        }
        .help("Reset zoom and pan")

    }
  }
}
