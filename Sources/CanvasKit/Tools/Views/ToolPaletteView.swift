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

  var body: some View {

    VStack(spacing: 0) {

      if let toolHandler = store.toolHandler {
        ForEach(Array(toolHandler.configuration.paletteItems.enumerated()), id: \.offset) { _, item in
          switch item {
            case .tool(let id):
              if let tool = toolHandler.registeredTool(for: id) {
                ToolButton(tool, handler: toolHandler)
              }
            case .divider:
              Divider()
                .padding(.vertical, 4)

            case .spacer(let minLength):
              Spacer(minLength: minLength)

            case .action(let action):
              ActionButton(action)
          }
        }
      }

    }  // END main vstack

    .padding(.vertical, configuration.paddingH)
    .padding(.horizontal, configuration.paddingH)
    .frame(width: configuration.width)
//    .buttonStyle(.plain)
//    .labelStyle(.iconOnly)
    .buttonStyle(.toolStyle)
    .glassEffectCompatible(configuration.glass, in: .capsule)

    // Padding separating tools from the edge of the app window
    .padding()
    .font(.title2)
  }
}

extension CanvasToolPalette {

  @ViewBuilder
  private func ToolButton(
    _ tool: any CanvasTool,
    handler: ToolHandler,
  ) -> some View {
    let isActive = handler.isActive(id: tool.id)

    Button {
      handler.setCommittedTool(id: tool.id)
    } label: {
      Label(tool.name, systemImage: tool.icon)
        .foregroundStyle(.primary)
        .opacity(isActive ? 1.0 : 0.8)
    }
    .help(tool.name)
    .environment(\.isEmphasised, isActive)

  }

  @ViewBuilder
  private func ActionButton(_ action: ToolPaletteAction) -> some View {
    switch action {
      case .resetZoomAndPan:
        Button {
          store.currentTransform.scale = 1.0
          store.currentTransform.translation = .zero
        } label: {
          Label("Re-centre artwork", systemImage: "viewfinder")
            .opacity(0.7)
        }
        .help("Reset zoom and pan")
    }
  }
}
