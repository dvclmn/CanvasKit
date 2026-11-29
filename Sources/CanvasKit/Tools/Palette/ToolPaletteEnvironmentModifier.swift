//
//  ToolPaletteEnvironmentModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 29/4/2026.
//

import SwiftUI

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

