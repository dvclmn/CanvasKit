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
    .buttonStyle(.toolButton(width: effectiveWidth))
    .padding(.vertical, configuration.paddingH)
    .padding(.horizontal, configuration.paddingH)
    .frame(width: configuration.width)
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
        ToolButtonView(
          toolHandler: toolHandler,
          tool: tool,
          toolbarWidth: effectiveWidth,
        )
      }
    }  // END vstack
  }
}
