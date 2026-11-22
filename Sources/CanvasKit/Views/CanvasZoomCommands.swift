//
//  CanvasZoomCommands.swift
//  CanvasKit
//
//  Created by Dave Coleman on 19/11/2026.
//

#if os(macOS)
import StringTools
import SwiftUI

/// Optional View menu commands for the canvas in the active window.
///
/// Register these in a scene's commands and publish a target from the window
/// with `canvasZoomCommandTarget(_:zoomRange:)`.
public struct CanvasZoomCommands: Commands {
  @FocusedValue(\.canvasZoomTarget) private var target
  private let presets: [Double]

  /// Creates zoom commands with a custom or standard set of preset scales.
  public init(presets: [Double] = CanvasZoomPresets.standard) {
    self.presets = Array(Set(presets.filter { $0.isFinite && $0 > 0 })).sorted()
  }

  public var body: some Commands {
    CommandGroup(after: .toolbar) {
      Button("Zoom In") {
        guard let target else { return }
        target.transform.wrappedValue.zoomIn(zoomRange: target.zoomRange)
      }
      .keyboardShortcut("=")
      .disabled(target == nil)

      Button("Zoom Out") {
        guard let target else { return }
        target.transform.wrappedValue.zoomOut(zoomRange: target.zoomRange)
      }
      .keyboardShortcut("-")
      .disabled(target == nil)

      Button("Actual Size") {
        guard let target else { return }
        target.transform.wrappedValue.zoom(to: 1, zoomRange: target.zoomRange)
      }
      .keyboardShortcut("0")
      .disabled(target?.zoomRange.contains(1) != true)

      Menu("Zoom to") {
        if let target {
          ForEach(availablePresets, id: \.self) { scale in
            Button {
              target.transform.wrappedValue.zoom(to: scale, zoomRange: target.zoomRange)
            } label: {
              Text(verbatim: scale.displayString(.percent))
            }
          }
        }
      }
      .disabled(availablePresets.isEmpty)
    }
  }

  private var availablePresets: [Double] {
    guard let target else { return [] }
    return presets.filter { target.zoomRange.contains($0) }
  }
}

private struct CanvasZoomTarget {
  let transform: Binding<CanvasTransform>
  let zoomRange: ClosedRange<Double>
}

extension FocusedValues {
  @Entry fileprivate var canvasZoomTarget: CanvasZoomTarget?
}

extension View {
  /// Makes a canvas available to ``CanvasZoomCommands`` throughout this window.
  ///
  /// Apply this once per window, using the same binding and effective range as
  /// the canvas. When a window contains several canvases, supply the binding
  /// for the canvas that should receive the commands.
  public func canvasZoomCommandTarget(
    _ transform: Binding<CanvasTransform>,
    zoomRange: ClosedRange<Double>,
  ) -> some View {
    let target = CanvasTransform.isValidZoomRange(zoomRange)
      ? CanvasZoomTarget(transform: transform, zoomRange: zoomRange)
      : nil
    return focusedSceneValue(\.canvasZoomTarget, target)
  }
}
#endif
