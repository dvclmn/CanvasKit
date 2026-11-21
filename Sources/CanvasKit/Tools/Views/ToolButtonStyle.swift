//
//  ToolButtonStyle.swift
//  CanvasKit
//
//  Created by Dave Coleman on 25/8/2026.
//

import SwiftUI
private import ViewTools

extension ButtonStyle where Self == ToolPaletteButtonStyle {
  static var toolStyle: Self { .init() }
}

// Maybe be applied to a specific `CanvasTool`, or other items
// such as Zoom to fit etc.
struct ToolPaletteButtonStyle: ButtonStyle {
  @Environment(\.isEmphasised) private var isEmphasised
  @Environment(\.toolPaletteConfiguration) private var toolPaletteConfiguration

  func makeBody(configuration: Configuration) -> some View {

    configuration.label
      .symbolVariant(isEmphasised ? .fill : .none)
      .symbolRenderingMode(.hierarchical)

      .frame(width: effectiveWidth, height: effectiveWidth)
      .background {
        if isEmphasised {
          Capsule()
        }
      }
      .contentShape(.capsule)

      .labelStyle(.iconOnly)
  }
}

extension ToolPaletteButtonStyle {
  private var effectiveWidth: CGFloat {
    toolPaletteConfiguration.width - (toolPaletteConfiguration.paddingH * 2)
  }
}
