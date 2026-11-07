//
//  CanvasSizeFrameModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 7/11/2026.
//

import SwiftUI

private struct CanvasSizeFrameModifier: ViewModifier {

  let size: Size<CanvasSpace>?

  func body(content: Content) -> some View {
    content
      .frame(
        width: size?.width,
        height: size?.height,
      )

  }
}
extension View {
  func canvasFrame(_ size: Size<CanvasSpace>?) -> some View {
    self.modifier(CanvasSizeFrameModifier(size: size))
  }
}
