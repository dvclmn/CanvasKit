//
//  CanvasKitTestConstants.swift
//  CanvasKit
//
//  Created by Dave Coleman on 29/8/2026.
//

import SwiftUI

@testable import CanvasKit

enum Constants {
  static let zoomRange: ClosedRange<Double> = 0.1...10
}

@MainActor
@Observable
final class TestTransform {
  var value: CanvasTransform

  init(scale: Double) { value = .init(scale: scale) }

  var binding: Binding<CanvasTransform> {
    Bindable(self).value
  }
}
