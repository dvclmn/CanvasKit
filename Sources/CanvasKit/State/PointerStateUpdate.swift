//
//  PointerStateUpdate.swift
//  CanvasKit
//
//  Created by Dave Coleman on 8/4/2026.
//

/// Requests a CanvasKit-owned pointer-state update.
///
/// Marquee drag observation is recorded directly from ``PointerDragPayload``
/// and published as ``CanvasDragEvent`` rather than passing through this type.
public enum PointerStateUpdate: Sendable {
  case tap(Point<ViewportSpace>)
  /// Legacy tool-generated hover request. CanvasKit observes physical hover directly.
  @available(*, deprecated, message: "Observe onCanvasHover for the pointer location and keep hit-test or snapped targets in app state. This request is ignored.")
  case hover(Point<ViewportSpace>)
}

extension PointerStateUpdate: CustomStringConvertible {
  public var description: String {
    switch self {
      case .tap(let point): "Tap \(point)"
      case .hover(let point): "Hover \(point)"
    }
  }
}
