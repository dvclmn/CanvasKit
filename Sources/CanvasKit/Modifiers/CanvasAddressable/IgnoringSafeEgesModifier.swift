//
//  IgnoringSafeEgesModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 8/11/2026.
//

import SwiftUI

extension View {
  public func canvasIgnoringSafeArea(edges: Edge.Set) -> some View {
    environment(\.ignoredSafeEdges, edges)
  }
}
