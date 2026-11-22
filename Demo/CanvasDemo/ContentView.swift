//
//  ContentView.swift
//  CanvasDemo
//
//  Created by Dave Coleman on 9/1/2026.
//

import CanvasKit
import SwiftUI

enum Constants {
  static let canvasSize: CGSize = CGSize(width: 380, height: 300)
}

struct ContentView: View {
  @State private var store: AppHandler = .init()
  @State private var transform: CanvasTransform
  @State private var clipping: CanvasClipping
  @State private var toolSelection: ToolSelection

  private let toolConfiguration: ToolConfiguration

  init(
    transform: CanvasTransform = .init(),
    toolConfiguration: ToolConfiguration = .default,
    toolSelection: ToolSelection = .default,
    clipping: CanvasClipping = .clipped,
  ) {
    self._transform = State(initialValue: transform)
    self.toolConfiguration = toolConfiguration
    self._toolSelection = State(initialValue: toolSelection)
    self._clipping = State(initialValue: clipping)
  }

  var body: some View {

    CanvasView(
      size: Constants.canvasSize,
      transform: $transform,
      toolConfiguration: toolConfiguration,
      toolSelection: $toolSelection
    ) {

      switch store.sampleContent {
        case .image(let sampleImg): SampleImageView(sampleImage: sampleImg)
        case .vectorShapes: VectorShapes()
        case .drawing: Text("Not yet")
      }
    } viewportOverlay: {

      switch store.sampleContent {
        case .image(let img): ImageAttributionView(image: img)
        default: EmptyView()
      }
    }
    .canvasZoomRange(0.1...20)
    .toolPalette(
      isEnabled: true,
      alignment: .topLeading,
      width: nil,
      horizontalPadding: nil,
    )

  }
}

#Preview {
  @Previewable @State var transform = CanvasTransform(
    translation: .zero,
    scale: 2,
  )
  @Previewable @State var toolSelection = ToolSelection(id: .pan)

  ContentView(
    transform: transform,
    toolConfiguration: .default,
    toolSelection: toolSelection
  )

  .frame(minWidth: 400, minHeight: 500)

}
