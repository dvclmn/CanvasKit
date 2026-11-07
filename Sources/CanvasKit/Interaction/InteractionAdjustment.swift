//
//  InteractionAdjustment.swift
//  InteractionKit
//
//  Created by Dave Coleman on 8/4/2026.
//

/// A state update requested in response to a canvas interaction.
/// Each case identifies the state to update.
public enum InteractionAdjustment: Sendable {

  /// Updates the canvas transform that positions artwork within the viewport.
  case transform(TransformStateUpdate)

  /// Records a tap or hover location in CanvasKit's pointer state.
  case pointer(PointerStateUpdate)
}

extension InteractionAdjustment: CustomStringConvertible {
  public var description: String {
    switch self {
      case .transform(let adj): "Transform: \(adj)"
      case .pointer(let adj): "Pointer: \(adj)"
    }
  }
}
