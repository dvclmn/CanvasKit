//
//  CanvasFeedbackEnvModifier.swift
//  CanvasKit
//
//  Created by Dave Coleman on 15/11/2026.
//

import SwiftUI

extension EnvironmentValues {
  /// Feedback context for descendants of the nearest canvas; `nil` outside it.
  @Entry public var canvasFeedbackContext: CanvasFeedbackContext? = nil
}

struct CanvasFeedbackEnvironmentModifier: ViewModifier {
  @Environment(CanvasHandler.self) private var store
  @Environment(\.explicitCanvasSize) private var explicitCanvasSize
  @Environment(\.zoomRange) private var zoomRange
  @State private var viewportSize: Size<ViewportSpace> = .zero

  func body(content: Content) -> some View {
    content
      .environment(\.canvasFeedbackContext, context)
      .onGeometryChange(for: Size<ViewportSpace>.self) { proxy in
          .init(fromCGSize: proxy.size)
      } action: { viewportSize = $0 }
  }

  private var context: CanvasFeedbackContext {
    .init(
      transform: store.currentTransform,
      canvasSize: store.coordinateSpaceMapper(in: explicitCanvasSize)?.canvasSize,
      viewportSize: viewportSize,
      zoomRange: zoomRange,
      toolSelection: store.hasTools ? store.committedToolSelection : nil,
      effectiveToolID: store.effectiveTool.id,
      interactionActivity: store.canvasInteractionActivity,
      input: store.latestFeedbackInput,
      transformBaseline: store.feedbackTransformBaseline,
    )
  }
}
