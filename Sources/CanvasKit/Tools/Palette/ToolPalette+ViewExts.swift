//
//  ToolPalette+ViewExts.swift
//  CanvasKit
//
//  Created by Dave Coleman on 29/11/2026.
//

import SwiftUI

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

extension CanvasView {
  /// Replaces the built-in palette with content in the canvas's palette overlay.
  ///
  /// Compose ``CanvasToolPalette`` and ``RegisteredCanvasTools`` to use the
  /// standard container and tools alongside custom controls. Apply this
  /// overload directly to the canvas before applying general view modifiers.
  public func toolPalette<Palette: View>(
    isEnabled: Bool = true,
    alignment: Alignment = .topLeading,
    width: CGFloat? = nil,
    horizontalPadding: CGFloat? = nil,
    disabledTools: Set<CanvasToolID> = [],
    @ViewBuilder content: () -> Palette,
  ) -> some View {
    CanvasViewBody(canvas: self, customPalette: content())
      .toolPalette(
        isEnabled: isEnabled,
        alignment: alignment,
        width: width,
        horizontalPadding: horizontalPadding,
        disabledTools: disabledTools,
      )
  }
}
