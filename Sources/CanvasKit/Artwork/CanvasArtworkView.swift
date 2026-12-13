//
//  CanvasSurfaceView.swift
//  CanvasKit
//
//  Created by Dave Coleman on 28/2/2026.
//

import SwiftUI

struct CanvasArtwork<Content: View>: View {
  @Environment(CanvasHandler.self) private var store
  @Environment(\.zoomClamped) private var zoom
  @Environment(\.rotation) private var rotation
  @Environment(\.panOffset) private var panOffset
  @Environment(\.explicitCanvasSize) private var explicitCanvasSize

  let rounding = Constants.artworkCornerRadius
  let lineWidth: Double = 1

  @ViewBuilder var content: () -> Content

  var body: some View {

    ArtworkDecomposed(
      rounding: rounding / zoom,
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
      store.updateArtworkGeometry(geometry)
    }

    // Visual indication of Canvas artwork bounds.
    .overlay {
      ArtworkOutline(
        rounding: rounding / zoom,
        lineWidth: lineWidth / zoom
      )
    }

    // `CanvasSpace` namespace declared before pan/zoom applied.
    .coordinateSpace(.named(CanvasSpace.canvas))

    // Important: For transforms the order needs to be 1. Scale, 2. Rotation, 3. Offset.
    .scaleEffect(zoom)

    // Rotation is modelled but not yet wired to user input.
    .rotationEffect(rotation, anchor: .center)
    .offset(panOffset)

    // Outside the visual effects, layout gives us the unpanned centre even
    // when the artwork extends beneath window chrome.
    .onGeometryChange(for: Point<ViewportSpace>.self) { proxy in
      let frame = proxy.frame(in: .named(ViewportSpace.viewport))
      return Point<ViewportSpace>(x: frame.midX, y: frame.midY)
    } action: { centre in
      store.artworkLayoutCentre = centre
    }

    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity,
      alignment: Constants.canvasAlignment,
    )
  }
}
