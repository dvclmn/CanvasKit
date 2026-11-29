//
//  CanvasView.swift
//  Lilypad
//
//  Created by Dave Coleman on 24/6/2025.
//

private import CoreTools
import SwiftUI
private import ViewTools

public struct CanvasView<Content, ViewportOverlay>: View
where Content: View, ViewportOverlay: View {

  /// Populated when the caller owns transform state externally.
  fileprivate let externalTransform: Binding<CanvasTransform>?
  fileprivate let externalCoordinateSpaceMapper: Binding<CoordinateSpaceMapper?>?
  fileprivate let externalPointerStyle: Binding<CanvasPointerStyle?>?
  fileprivate let externalToolSelection: Binding<ToolSelection>?

  fileprivate let toolConfiguration: ToolConfiguration?

  /// Used only if a user passes in a canvas size value.
  /// Otherwise size is measured internally.
  let explicitCanvasSize: Size<CanvasSpace>?
  let content: () -> Content
  let viewportOverlay: () -> ViewportOverlay

  /// Creates an interactive canvas around SwiftUI content.
  ///
  /// - Parameters:
  ///   - size: Optional fixed canvas size. Pass `nil` to measure the content.
  ///   - transform: Optional external source of truth for pan, zoom, and rotation.
  ///   - coordinateSpaceMapper: Optional binding that receives the current mapper.
  ///   - pointerStyle: Optional binding that receives the style resolved by the current tool.
  ///   - toolConfiguration: Optional initial tool catalogue and shortcut policy.
  ///     With `nil`, the canvas uses fallback Select behaviour without tool
  ///     shortcuts or a palette. An empty catalogue also falls back to Select.
  ///   - toolSelection: Optional parent-owned committed tool selection. The
  ///     selection is normalised against `toolConfiguration`, synchronised in
  ///     both directions, and never receives transient key-held overrides. If
  ///     omitted, selection starts with the first registered tool, or Select
  ///     when the catalogue is absent or empty.
  ///   - content: The artwork or document view rendered inside the canvas.
  public init(
    size: CGSize? = nil,
    transform: Binding<CanvasTransform>? = nil,
    coordinateSpaceMapper: Binding<CoordinateSpaceMapper?>? = nil,
    pointerStyle: Binding<CanvasPointerStyle?>? = nil,
    toolConfiguration: ToolConfiguration? = nil,
    toolSelection: Binding<ToolSelection>? = nil,
    @ViewBuilder content: @escaping () -> Content,
    @ViewBuilder viewportOverlay: @escaping () -> ViewportOverlay,
  ) {
    self.explicitCanvasSize = size.map { Size<CanvasSpace>(fromCGSize: $0) }
    self.externalTransform = transform
    self.externalCoordinateSpaceMapper = coordinateSpaceMapper
    self.externalPointerStyle = pointerStyle
    self.externalToolSelection = toolSelection
    self.toolConfiguration = toolConfiguration
    self.content = content
    self.viewportOverlay = viewportOverlay
  }

  public var body: some View {
    CanvasViewBody<Content, ViewportOverlay, EmptyView>(
      canvas: self,
      customPalette: nil,
    )
  }
}

extension CanvasView {
  public init(
    size: CGSize? = nil,
    transform: Binding<CanvasTransform>? = nil,
    coordinateSpaceMapper: Binding<CoordinateSpaceMapper?>? = nil,
    pointerStyle: Binding<CanvasPointerStyle?>? = nil,
    toolConfiguration: ToolConfiguration? = nil,
    toolSelection: Binding<ToolSelection>? = nil,
    @ViewBuilder content: @escaping () -> Content,
  ) where ViewportOverlay == EmptyView {
    self.init(
      size: size,
      transform: transform,
      coordinateSpaceMapper: coordinateSpaceMapper,
      pointerStyle: pointerStyle,
      toolConfiguration: toolConfiguration,
      toolSelection: toolSelection,
      content: content,
      viewportOverlay: { EmptyView() },
    )
  }
}

struct CanvasViewBody<Artwork: View, ViewportOverlay: View, Palette: View>: View {
  @Environment(\.toolPaletteConfiguration) private var configuration
  @Environment(\.isShowingToolPalette) private var isShowingToolPalette

  @State private var store: CanvasHandler

  private let canvas: CanvasView<Artwork, ViewportOverlay>
  private let customPalette: Palette?

  init(canvas: CanvasView<Artwork, ViewportOverlay>, customPalette: Palette?) {
    self.canvas = canvas
    self.customPalette = customPalette
    self._store = State(
      initialValue: .init(
        toolConfiguration: canvas.toolConfiguration,
        toolSelection: canvas.externalToolSelection?.wrappedValue,
        currentTransform: canvas.externalTransform?.wrappedValue ?? .identity,
      )
    )
  }

  var body: some View {
    @Bindable var store = store

    CanvasCoreView(content: canvas.content)

      // User input modifiers, `onSwipeGesture`, `onTapGesture`, etc.
      // These wrap the canvas only, so their invisible event-capture overlays
      // don't sit above the tool picker.
      .modifier(InteractionModifiers())
      .overlay { canvas.viewportOverlay() }

      .canvasPointerStyle(store.pointerStyle)
      
      // Artwork geometry, gestures and overlays share the safe viewport origin.
      .coordinateSpace(.named(ViewportSpace.viewport))
      .overlay(alignment: configuration.alignment) {
        if isShowingToolPalette {
          if let customPalette {
            customPalette
          } else if store.hasToolPaletteContent {
            CanvasToolPalette {
              RegisteredCanvasTools()
            }
          }
        }
      }

      // Adds canvas transform and mapped pointer values to the Environment (for internal use only)
      .modifier(TransformStateEnvironmentModifier())
      .modifier(PointerEnvironmentModifier())
      .modifier(CanvasFeedbackEnvironmentModifier())

      // The external binding owns the transform when supplied. On appearance,
      // hydrate this CanvasView's newly created handler from that value; then
      // keep local interaction updates and external programmatic updates in sync.
      .bindModel(
        debounce: .noDebounce,
        $store.currentTransform,
        to: canvas.externalTransform,
        initially: .viewToModel,
      )

      // The parent owns committed selection when a binding is supplied. The
      // handler was seeded from that binding in init; model-to-view initial
      // synchronisation writes any catalogue normalisation back to the parent.
      .bindModel(
        debounce: .noDebounce,
        $store.committedToolSelection,
        to: canvas.externalToolSelection,
        initially: .modelToView,
      ) { _ in
        // A parent can later supply an id that is absent from the catalogue.
        // The computed model setter repairs it; reflect that repaired value
        // even when the normalised model value itself did not change.
        let normalisedSelection = store.committedToolSelection
        guard canvas.externalToolSelection?.wrappedValue != normalisedSelection else { return }
        canvas.externalToolSelection?.wrappedValue = normalisedSelection
      }

      .syncValue(
        store.coordinateSpaceMapper(in: canvas.explicitCanvasSize),
        to: canvas.externalCoordinateSpaceMapper,
      )

      .syncValue(store.pointerStyle, to: canvas.externalPointerStyle)

      // Listens for keys pressed based on ToolHandler's `keysToWatch`
      .onCanvasToolKeyboardPress()

      // Listens for Modifier key presses and adds to Environment
      .modifierKeys { modifiers in
        store.updateModifiers(.init(from: modifiers))
      }

      .environment(\.explicitCanvasSize, canvas.explicitCanvasSize)
      .environment(\.canvasInteractionActivity, store.canvasInteractionActivity)
      .environment(\.canvasEffectiveToolID, store.effectiveTool.id)
      .environment(store)

      .onDisappear {
        canvas.externalCoordinateSpaceMapper?.wrappedValue = nil
        canvas.externalPointerStyle?.wrappedValue = nil
      }

  }
}
