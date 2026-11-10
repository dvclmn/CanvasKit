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

    VStack(spacing: 4) {

      if let toolHandler = store.toolHandler, !toolHandler.tools.isEmpty {
        MainTools(toolHandler)
        Divider()
      }

      Button {
        store.currentTransform.scale = 1.0
        store.currentTransform.translation = .zero

      } label: {
        Label("Re-centre artwork", systemImage: "viewfinder")
          .opacity(0.7)
      }

    }  // END main vstack

    .padding(.vertical, configuration.paddingH)
    .padding(.horizontal, configuration.paddingH)
    .frame(width: configuration.width)
    .buttonStyle(.toolStyle)
    .glassEffectCompatible(configuration.glass, in: .capsule)

    // Padding seperating Tools from edge of the app window
    .padding()
    .font(.title2)
  }
}

extension CanvasToolPalette {

  @ViewBuilder
  private func MainTools(_ toolHandler: ToolHandler) -> some View {
    VStack(spacing: 0) {
      ForEach(toolHandler.tools, id: \.id) { tool in

        let isActive: Bool = toolHandler.isActive(id: tool.id)

        Button {
          toolHandler.setCommittedTool(id: tool.id)
        } label: {
          Label(tool.name, systemImage: tool.icon)
            .foregroundStyle(.primary)
            .opacity(isActive ? 1.0 : 0.8)
            .background {
              if isActive {
                Capsule()
                //            .fill(TintShapeStyle())
                //            RoundedRectangle(cornerRadius: 5)
                //              .fill(.quaternary)
              }
            }
            .contentShape(.capsule)
        }
        .help(tool.name)
      }
    }  // END vstack
  }
}
