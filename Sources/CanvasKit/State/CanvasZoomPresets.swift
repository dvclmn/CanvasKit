//
//  CanvasZoomPresets.swift
//  CanvasKit
//
//  Created by Dave Coleman on 19/11/2026.
//

/// Common choices for zoom menus and other controls.
public enum CanvasZoomPresets {
  /// Scales from 12.5% to 800%, in ascending order. A scale of `1` is 100%.
  public static let standard: [Double] = [0.125, 0.25, 0.5, 0.75, 1, 1.5, 2, 4, 8]
}
