//
//  ArtworkOutline.swift
//  CanvasKit
//
//  Created by Dave Coleman on 7/11/2026.
//

import SwiftUI

struct ArtworkOutline: View {
  // @Environment(AppHandler.self) private var store

  // Rounding and line width should come in already unzoomed
  let rounding: Double
  let lineWidth: Double

  var body: some View {

    RoundedRectangle(cornerRadius: rounding)
      .fill(.clear)
      .stroke(
        .gray.opacity(0.2),
        lineWidth: lineWidth,
      )
      // The goal here is to add just a hint of the canvas artwork's
      // colour(s) in the stroke, via the material
      .stroke(
        .regularMaterial.opacity(0.2),
        lineWidth: lineWidth,
      )
      .allowsHitTesting(false)

  }
}

