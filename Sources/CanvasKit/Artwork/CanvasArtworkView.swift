//
//  CanvasSurfaceView.swift
//  CanvasKit
//
//  Created by Dave Coleman on 28/2/2026.
//

import SwiftUI

struct CanvasArtwork<Content: View>: View {
  @Environment(CanvasHandler.self) private var store
  @Environment(\.zoomRange) private var zoomRange
//  @Environment(\.canvasAnchor) private var canvasAnchor
  @Environment(\.explicitCanvasSize) private var explicitCanvasSize

  let rounding: Double = 4
  let lineWidth: Double = 1

  @ViewBuilder var content: () -> Content

  var body: some View {
    let _ = CanvasInteractionTrace.record(
      "artwork body: translation=\(store.currentTransform.translation.cgSize), scale=\(store.currentTransform.scale)"
    )

    ArtworkDecomposed(
      rounding: unZoomed(rounding),
      explicitCanvasSize: explicitCanvasSize,
      content: content,
    )

    // Even an explicit document size can be rounded by layout. Measure both
    // spaces together so the mapper compares the same bounds before/after zoom.
    .onGeometryChange(for: ArtworkGeometry.self) { [explicitCanvasSize] proxy in
      ArtworkGeometry(
        frame: .init(fromRect: proxy.frame(in: .named(ViewportSpace.viewport))),
        layoutSize: .init(fromCGSize: proxy.size),
        explicitCanvasSize: explicitCanvasSize,
      )
    } action: { geometry in
      CanvasInteractionTrace.record("artwork geometry: frame=\(geometry.frame.cgRect)")
      store.updateArtworkGeometry(geometry)
    }

    // Visual indication of Canvas artwork bounds.
    .overlay {
      ArtworkOutline(
        rounding: unZoomed(rounding),
        lineWidth: unZoomed(lineWidth)
      )
    }

    // `CanvasSpace` namespace declared before pan/zoom applied.
    .coordinateSpace(.named(CanvasSpace.canvas))

    // Important: For transforms the order needs to be 1. Scale, 2. Rotation, 3. Offset.
    .scaleEffect(store.currentTransform.scale.clamped(to: zoomRange))

    // Rotation is modelled but not yet wired to user input.
    .rotationEffect(store.currentTransform.rotation, anchor: .center)
    .offset(store.currentTransform.translation.cgSize)

    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity,
      alignment: Constants.canvasAlignment,
    )
  }
}

extension CanvasArtwork {

  private func unZoomed(_ value: Double) -> Double {
    value.removingZoom(store.currentTransform.scale, across: zoomRange)
  }
}
