//
//  PointerDragBehaviour.swift
//  CanvasKit
//
//  Created by Dave Coleman on 14/1/2026.
//

import SwiftUI

/// Defines the drag interaction mode applied by `PointerDragModifier`.
public enum PointerDragBehaviour: Equatable, Sendable {

  /// An anchored drag from the origin to the current pointer position.
  ///
  /// This produces ordered rectangle endpoints suitable for lasso or marquee
  /// selection. Set `showsOverlay` to false to receive the same rectangle
  /// events without drawing CanvasKit’s overlay. A nil `dragMarqueeColour`
  /// also hides the overlay.
  case marquee(showsOverlay: Bool)

  /// A marquee drag with the default overlay.
  public static var marquee: Self { .marquee(showsOverlay: true) }

  /// Frame-to-frame drag deltas, optionally constrained to an axis.
  case continuous(axes: Axis.Set = .both)
}

extension PointerDragBehaviour {

  public var name: String {
    switch self {
      case .marquee(_): "Marquee"
      case .continuous(let axes): "Continuous (\(axes))"
    }
  }

  var showsMarquee: Bool {
    guard case .marquee(let showsOverlay) = self else { return false }
    return showsOverlay
  }

  public var isMarquee: Bool {
    if case .marquee(_) = self { return true }
    return false
  }
}

extension Axis.Set {
  public static var both: Axis.Set { [.horizontal, .vertical] }
}
