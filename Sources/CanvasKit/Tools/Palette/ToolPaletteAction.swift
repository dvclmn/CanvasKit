//
//  ToolPaletteAction.swift
//  CanvasKit
//
//  Created by Dave Coleman on 11/11/2026.
//

/// Commands that act on the canvas without becoming the selected tool.
public enum ToolPaletteAction: Sendable, Equatable {
  /// Restores 100% scale and zero translation, preserving rotation.
  /// This does not calculate a scale that fits the artwork into the viewport.
  case resetZoomAndPan
}
