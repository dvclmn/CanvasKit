//
//  IgnoringSafeEgesModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 8/11/2026.
//

import SwiftUI

extension View {
  /// Allows the artwork to extend into the specified container safe-area edges.
  /// Canvas gestures and viewport overlays use the safe viewport bounds.
  public func canvasIgnoringSafeArea(edges: Edge.Set) -> some View {
    environment(\.ignoredSafeEdges, edges)
  }
}
