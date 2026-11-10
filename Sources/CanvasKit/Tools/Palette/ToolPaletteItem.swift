//
//  ToolPaletteItem.swift
//  CanvasKit
//
//  Created by Dave Coleman on 10/11/2026.
//

import Foundation

/// A presentation item in a tool palette, independent of runtime selection.
public enum ToolPaletteItem: Sendable, Equatable {
  case tool(CanvasToolID)
  case divider
  case spacer(minLength: CGFloat? = nil)
  case action(ToolPaletteAction)
}

/// Commands that act on the canvas without becoming the selected tool.
public enum ToolPaletteAction: Sendable, Equatable {
  /// Restores 100% scale and zero translation, preserving rotation.
  /// This does not calculate a scale that fits the artwork into the viewport.
  case resetZoomAndPan
}

/// Inserts Select, Pan and Zoom at this position in a ``ToolsBuilder``.
public struct DefaultTools: Sendable {
  public init() {}
}

/// Inserts a palette button that restores 100% scale and zero translation.
/// The current tool and canvas rotation are preserved.
public struct ResetZoomAndPan: Sendable {
  public init() {}
}
