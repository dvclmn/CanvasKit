//
//  CanvasDimming.swift
//  CanvasKit
//
//  Created by Dave Coleman on 5/8/2026.
//

import SwiftUI

struct CanvasClippingModifier: ViewModifier {
  let clipping: CanvasClipping
  let cornerRadius: Double
  let artworkFrame: CGRect?

  func body(content: Content) -> some View {
    let artworkShape = CanvasArtworkShape(frame: artworkFrame, cornerRadius: cornerRadius)

    switch clipping.resolved {
      case .clipped:
        content.clipShape(artworkShape)
      case .dimmed:
        content.mask {
          CanvasDimmingMask(
            artworkShape: artworkShape,
            outsideOpacity: 1 - clipping.normalisedDimmingAmount,
          )
        }
      case .none:
        content
    }
  }
}

private struct CanvasArtworkShape: Shape {
  let frame: CGRect?
  let cornerRadius: Double

  func path(in rect: CGRect) -> Path {
    RoundedRectangle(cornerRadius: cornerRadius).path(in: frame ?? rect)
  }
}

/// Preserves full opacity inside the artwork and reduces opacity over the
/// rest of the drawing region, including any ignored safe-area edges.
private struct CanvasDimmingMask: View {
  let artworkShape: CanvasArtworkShape
  let outsideOpacity: Double

  var body: some View {
    GeometryReader { proxy in
      ZStack {
        if artworkShape.frame != nil {
          Rectangle().fill(.white.opacity(outsideOpacity))
        } else if let viewportBounds = proxy.bounds(of: .named(ViewportSpace.artworkViewport))
          ?? proxy.bounds(of: .named(ViewportSpace.viewport))
        {
          Path(viewportBounds).fill(.white.opacity(outsideOpacity))
        }

        artworkShape.fill(.white)
      }
    }
    .allowsHitTesting(false)
  }
}
