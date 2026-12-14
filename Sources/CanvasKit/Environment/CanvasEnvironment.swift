//
//  CanvasEnvironment.swift
//  CanvasKit
//
//  Created by Dave Coleman on 21/4/2026.
//

import SwiftUI

// MARK: - General
extension EnvironmentValues {
  /// A concrete canvas size, if passed by the caller. Otherwise the canvas size
  /// comes from the artwork's measured local layout extent.
  @Entry var explicitCanvasSize: Size<CanvasSpace>?
  @Entry var ignoredSafeEdges: Edge.Set = []

  /// Feedback context for descendants of the nearest canvas; `nil` outside it.
  @Entry public var canvasFeedbackContext: CanvasFeedbackContext? = nil

  /// Pass nil to disable marquee rendering entirely
  @Entry public var dragMarqueeColour: Color? = .accentColor

}

// MARK: - Tools
extension EnvironmentValues {

  /// The tool currently resolving input in the nearest ``CanvasView``, including
  /// key-held overrides. `nil` outside a canvas; Select for a canvas without tools.
  ///
  /// Read this from canvas content or a viewport overlay to gate custom input
  /// capture. Use ``ToolSelection`` for the parent-owned committed selection.
  @Entry public var canvasEffectiveToolID: CanvasToolID? = nil

  @Entry var isShowingToolPalette: Bool = false
  @Entry var toolPaletteConfiguration: ToolPaletteConfiguration = .init()
  @Entry var disabledPaletteTools: Set<CanvasToolID> = []
}

// MARK: - Canvas Events
extension EnvironmentValues {

  /// The interaction kinds currently active in the nearest ``CanvasView``.
  ///
  /// The value is ``CanvasInteractionActivity/none`` outside a canvas and after
  /// all interactions have ended or been cancelled.
  @Entry public var canvasInteractionActivity: CanvasInteractionActivity = .none

  /// Mapped pointer observations used internally by Canvas event modifiers.
  @Entry var pointerTapDelivery: PointerEventDelivery<Point<CanvasSpace>>?
  @Entry var pointerHover: Point<CanvasSpace>?
  @Entry var canvasDragDelivery: PointerEventDelivery<CanvasDragEvent>?
}

// MARK: - Transform
extension EnvironmentValues {

  @Entry var canvasTransform: Binding<CanvasTransform> = .constant(.identity)

  @Entry public var panOffset: CGSize = .zero
  @Entry public var rotation: Angle = .zero

  /// Important: This zoom level is not clamped.
  /// For clamped zoom use ``zoomClamped``, which clamps by ``zoomRange``
  @Entry public var zoomLevel: Double = 1.0

  @Entry @_spi(Internal) public var zoomRange: ClosedRange<Double> = 0.2...10
  @Entry @_spi(Internal) public var zoomSensitivity: Double = 0.5

  /// The scale used to render artwork in the configured zoom range.
  public var zoomClamped: Double {
    CanvasTransform(scale: zoomLevel).effectiveScale(in: zoomRange)
  }

}
