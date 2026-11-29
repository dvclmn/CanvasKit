//
//  ToolPalette+ViewExts.swift
//  CanvasKit
//
//  Created by Dave Coleman on 29/11/2026.
//

import SwiftUI

extension View {

  public func toolPalette<T: View>(
    isEnabled: Bool = true,
    alignment: Alignment = .topLeading,
    width: CGFloat? = nil,
    horizontalPadding: CGFloat? = nil,
    disabledTools: Set<CanvasToolID>,
    content: @ViewBuilder () -> T,
  ) -> some View {
    self.modifier(
      ToolPaletteCustomContentModifier(
        isShowing: isEnabled,
        configuration: .init(
          alignment: alignment,
          width: width ?? ToolPaletteConfiguration.defaultWidth,
          paddingH: horizontalPadding ?? ToolPaletteConfiguration.defaultPaddingH,
        ),
        disabledTools: disabledTools,
        customContent: content,
      )
    )
  }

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
