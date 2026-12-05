//
//  CanvasTransformBindingTests.swift
//  CanvasKit
//
//  Created by Dave Coleman on 12/8/2026.
//

import AppKit
import SwiftUI
import Testing

@_spi(Internal) @testable import CanvasKit

struct CanvasTransformBindingTests {

  @Test @MainActor
  func externalTransformSurvivesCanvasRecreationAndRemainsBidirectional() async throws {
    let initialTransform = CanvasTransform(
      translation: .init(width: 42, height: -18),
      scale: 2.5,
      rotation: .degrees(17),
    )
    let model = TransformLifecycleModel(transform: initialTransform)
    let recorder = TransformHandlerRecorder()
    let window = host(model, recorder: recorder)
    defer { window.close() }

    #expect(await waitUntil { recorder.handlers.count == 1 })
    let firstHandler = try #require(recorder.handlers.first)
    #expect(model.transform == initialTransform)
    #expect(await waitUntil { recorder.zoom == initialTransform.scale })

    let pinch = try #require(recorder.pinch)
    pinch(1.75)
    #expect(model.transform.scale == 1.75)
    #expect(model.transform.translation == initialTransform.translation)
    #expect(model.transform.rotation == initialTransform.rotation)
    #expect(await waitUntil { recorder.zoom == 1.75 })

    let externalUpdate = CanvasTransform(translation: .init(width: 64, height: 8), scale: 4)
    model.transform = externalUpdate
    #expect(await waitUntil { recorder.zoom == 4 && model.mapper?.zoom == 4 })

    model.zoomRange = 0.5...2
    #expect(await waitUntil { recorder.zoom == 2 && model.mapper?.zoom == 2 })
    #expect(model.transform == externalUpdate)

    model.showsCanvas = false
    #expect(await waitUntil { recorder.disappearedHandlers.count == 1 })
    model.showsCanvas = true

    #expect(await waitUntil { recorder.handlers.count == 2 })
    let reconstructedHandler = try #require(recorder.handlers.last)
    #expect(firstHandler !== reconstructedHandler)
    #expect(model.transform == externalUpdate)
    #expect(await waitUntil { recorder.zoom == 2 && model.mapper?.zoom == 2 })
    let recreatedPinch = try #require(recorder.pinch)
    recreatedPinch(0.8)
    #expect(model.transform.scale == 0.8)
    #expect(await waitUntil { recorder.zoom == 0.8 })
  }

  @Test @MainActor
  func omittedBindingKeepsGestureZoomLocally() async throws {
    let model = TransformLifecycleModel(transform: .init(scale: 4))
    model.usesLocalTransform = true
    let recorder = TransformHandlerRecorder()
    let window = host(model, recorder: recorder)
    defer { window.close() }

    #expect(await waitUntil { recorder.zoom == 1 && model.mapper?.zoom == 1 })
    let pinch = try #require(recorder.pinch)
    pinch(2)
    #expect(await waitUntil { recorder.zoom == 2 && model.mapper?.zoom == 2 })
    #expect(model.transform.scale == 4)
  }

  @MainActor
  private func host(_ model: TransformLifecycleModel, recorder: TransformHandlerRecorder) -> NSWindow {
    let hostingView = NSHostingView(
      rootView: TransformLifecycleHost(model: model, recorder: recorder)
    )
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 320, height: 240),
      styleMask: [.borderless],
      backing: .buffered,
      defer: false,
    )
    window.isReleasedWhenClosed = false
    window.contentView = hostingView
    window.orderFrontRegardless()
    return window
  }
}

@MainActor
@Observable
private final class TransformLifecycleModel {
  var transform: CanvasTransform
  var usesLocalTransform = false
  var showsCanvas = true
  var zoomRange = 0.2...10.0
  var mapper: CoordinateSpaceMapper?

  init(transform: CanvasTransform) {
    self.transform = transform
  }
}

@MainActor
private final class TransformHandlerRecorder {
  var zoom: Double?
  var pinch: ((Double) -> Void)?
  private(set) var handlers: [CanvasHandler] = []
  private(set) var disappearedHandlers: [CanvasHandler] = []

  func recordAppearance(of handler: CanvasHandler) {
    guard !handlers.contains(where: { $0 === handler }) else { return }
    handlers.append(handler)
  }

  func recordDisappearance(of handler: CanvasHandler) {
    guard !disappearedHandlers.contains(where: { $0 === handler }) else { return }
    disappearedHandlers.append(handler)
  }
}

private struct TransformLifecycleHost: View {
  @Bindable var model: TransformLifecycleModel
  let recorder: TransformHandlerRecorder

  var body: some View {
    Group {
      if model.showsCanvas {
        CanvasView(
          size: CGSize(width: 200, height: 120),
          transform: model.usesLocalTransform ? nil : $model.transform,
          coordinateSpaceMapper: $model.mapper,
        ) {
          TransformHandlerProbe(recorder: recorder)
        }
        .canvasZoomRange(model.zoomRange)
      }
    }
  }
}

private struct TransformHandlerProbe: View {
  @Environment(\.canvasTransform) private var transform
  @Environment(\.zoomClamped) private var zoom
  @Environment(\.zoomRange) private var zoomRange
  @Environment(CanvasHandler.self) private var handler
  let recorder: TransformHandlerRecorder

  var body: some View {
    Color.clear
      .onAppear {
        recorder.pinch = { scale in
          handler.processInteraction(
            .pinch(scale: scale),
            phase: .changed,
            modifiers: [],
            zoomRange: zoomRange,
            transform: transform,
          )
        }
        recorder.recordAppearance(of: handler)
      }
      .onChange(of: zoom, initial: true) { recorder.zoom = zoom }
      .onDisappear {
        recorder.pinch = nil
        recorder.recordDisappearance(of: handler)
      }
  }
}

@MainActor
private func waitUntil(
  timeout: Duration = .seconds(1),
  _ condition: @MainActor () -> Bool,
) async -> Bool {
  let clock = ContinuousClock()
  let deadline = clock.now.advanced(by: timeout)

  while clock.now < deadline {
    if condition() { return true }
    try? await clock.sleep(for: .milliseconds(10))
  }

  return condition()
}
