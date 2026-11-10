//
//  ToolButtonStyle.swift
//  CanvasKit
//
//  Created by Dave Coleman on 25/8/2026.
//

import SwiftUI
private import ViewTools

extension ButtonStyle where Self == ToolPaletteButtonStyle {
//  static func toolStyle() -> Self { Self(tool: tool) }
  static var toolStyle: Self { .init() }
}

// Maybe be applied to a specific `CanvasTool`, or other items such as
// Zoom to fit etc.
struct ToolPaletteButtonStyle: ButtonStyle {
  @Environment(\.isEmphasised) private var isEmphasised
  @Environment(\.toolPaletteConfiguration) private var toolPaletteConfiguration
  //  @Environment(\.strokeConfig) private var strokeConfig
  //  @Environment(\.isInControlGroup) private var isInControlGroup
  //  @Environment(\.isEnabled) private var isEnabled
  //  @Environment(\.frameHeight) private var frameHeight
  //  @Environment(\.isBackgroundHidden) private var isBackgroundHidden
  
//  public init() {}

//  let tool: any CanvasTool

  // Tool button is square, just one length needed
//  let width: CGFloat
  
  func makeBody(configuration: Configuration) -> some View {

    configuration.label
      .symbolVariant(isEmphasised ? .fill : .none)
      .symbolRenderingMode(.hierarchical)

      .frame(width: effectiveWidth, height: effectiveWidth)
      .background {
        if isEmphasised {
          Capsule()
          //            .fill(TintShapeStyle())
          //            RoundedRectangle(cornerRadius: 5)
          //              .fill(.quaternary)
        }
      }
      .contentShape(.capsule)

      .labelStyle(.iconOnly)
    //      .tint(.gray)
    //      .border(Color.green.opacity(0.3))
  }
}

extension ToolPaletteButtonStyle {
  private var effectiveWidth: CGFloat {
    toolPaletteConfiguration.width - (toolPaletteConfiguration.paddingH * 2)
  }
}
