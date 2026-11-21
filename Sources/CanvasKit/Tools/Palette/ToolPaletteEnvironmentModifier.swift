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

extension View {
  public func toolPalette(
    isEnabled: Bool = true,
    alignment: Alignment = .topLeading,
    width: CGFloat? = nil,
    horizontalPadding: CGFloat? = nil,
  ) -> some View {
    toolPalette(
      isEnabled: isEnabled,
      alignment: alignment,
      width: width,
      horizontalPadding: horizontalPadding,
      disabledTools: [],
    )
  }

  /// Configures the palette and disables the buttons for the supplied tool IDs.
  ///
  /// Derive `disabledTools` from your view's state to update the palette as
  /// conditions change. Tool selection and keyboard shortcuts operate independently
  /// of this palette setting.
  public func toolPalette(
    isEnabled: Bool = true,
    alignment: Alignment = .topLeading,
    width: CGFloat? = nil,
    horizontalPadding: CGFloat? = nil,
    disabledTools: Set<CanvasToolID>,
  ) -> some View {
    self.modifier(
      ToolPaletteEnvironmentModifier(
        isShowing: isEnabled,
        configuration: .init(
          alignment: alignment,
          width: width ?? ToolPaletteConfiguration.defaultWidth,
          paddingH: horizontalPadding ?? ToolPaletteConfiguration.defaultPaddingH,
        ),
        disabledTools: disabledTools,
      )
    )
  }
}
