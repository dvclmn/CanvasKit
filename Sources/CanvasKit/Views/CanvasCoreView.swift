//
//  CanvasCoreView.swift
//  BaseComponents
//
//  Created by Dave Coleman on 6/8/2025.
//

import SwiftUI

struct CanvasCoreView<Content: View>: View {

  @Environment(\.ignoredSafeEdges) private var ignoredSafeEdges
  @ViewBuilder var content: () -> Content

  var body: some View {
    Color.clear
      .background {
        Color.clear
          .overlay(alignment: Constants.canvasAlignment) {
            CanvasArtwork(content: content)
          }
          .coordinateSpace(.named(ViewportSpace.artworkViewport))
          .ignoresSafeArea(.container, edges: ignoredSafeEdges)
      }
  }
}
