//
//  UnitPoint+Helpers.swift
//  CanvasKit
//
//  Created by Dave Coleman on 21/4/2026.
//

import SwiftUI

extension UnitPoint {
  /// Returns an `Alignment` for named `UnitPoint`s.
  /// Nonstandard points (e.g. `UnitPoint(x: 0.25, y: 0.75)`) return `nil`
  package var alignment: Alignment? {
    switch self {
      case .center: .center
      case .top: .top
      case .bottom: .bottom
      case .leading: .leading
      case .trailing: .trailing
      case .topLeading: .topLeading
      case .topTrailing: .topTrailing
      case .bottomLeading: .bottomLeading
      case .bottomTrailing: .bottomTrailing
      default: nil
    }
  }
}
