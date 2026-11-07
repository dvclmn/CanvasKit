//
//  CanvasCoreView.swift
//  BaseComponents
//
//  Created by Dave Coleman on 6/8/2025.
//

import SwiftUI

struct CanvasCoreView<Content: View>: View {

  @ViewBuilder var content: () -> Content

  var body: some View {
    Color.clear
      .overlay(alignment: Constants.canvasAlignment) {
        CanvasArtwork(content: content)
      }
    // TODO: Is this what needs to be adjusted, to bring back
    // correct Canvas clipping?
      .clipped()

      // View now covers full width/height provided to it, no longer
      // cares about pan zoom etc, so is considered `ViewportSpace`.
      .coordinateSpace(.named(ViewportSpace.viewport))
  }
}
