//
//  ToolPaletteEnvironmentModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 29/4/2026.
//

import SwiftUI

struct ToolPaletteCustomContentModifier<CustomContent: View>: ViewModifier {

  let isShowing: Bool
  let configuration: ToolPaletteConfiguration
  let disabledTools: Set<CanvasToolID>
  let customContent: CustomContent

  init(
    isShowing: Bool,
    configuration: ToolPaletteConfiguration,
    disabledTools: Set<CanvasToolID>,
    @ViewBuilder customContent: () -> CustomContent,
  ) {
    self.isShowing = isShowing
    self.configuration = configuration
    self.disabledTools = disabledTools
    self.customContent = customContent()
  }

  func body(content: Content) -> some View {
    content
      .modifier(
        ToolPaletteEnvironmentModifier(
          isShowing: isShowing,
          configuration: configuration,
          disabledTools: disabledTools,
        )
      )
      .overlay(alignment: configuration.alignment) {
        customContent
      }
  }
}

struct ToolPaletteEnvironmentModifier: ViewModifier {

  let isShowing: Bool
  let configuration: ToolPaletteConfiguration
  let disabledTools: Set<CanvasToolID>

  func body(content: Content) -> some View {
    content
      .environment(\.isShowingToolPalette, isShowing)
      .environment(\.toolPaletteConfiguration, configuration)
      .environment(\.disabledPaletteTools, disabledTools)
  }
}
