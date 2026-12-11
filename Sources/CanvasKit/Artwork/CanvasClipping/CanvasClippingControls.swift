//
//  CanvasClippingControl.swift
//  CanvasKit
//
//  Created by Dave Coleman on 5/5/2026.
//

import SwiftUI

public struct CanvasClippingControls<SliderView: View>: View {

  // The other clipping modes have no associated dimming amount.
  @State private var lastDimmingAmount: Double

  @Binding private var clipping: CanvasClipping
  private let spacing: CGFloat
  private let slider: ((Binding<Double>) -> SliderView)?

  private init(
    clipping: Binding<CanvasClipping>,
    spacing: CGFloat,
    slider: ((Binding<Double>) -> SliderView)?,
  ) {
    self._clipping = clipping
    self.spacing = spacing
    self.slider = slider

    let dimming = clipping.wrappedValue.activeDimmingAmount ?? CanvasClipping.defaultDimmingAmount
    self._lastDimmingAmount = State(initialValue: dimming)
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: spacing) {
      Picker("Clipping", selection: meta) {
        ForEach(CanvasClipping.Meta.allCases) { mode in
          Text(mode.displayString).tag(mode)
        }
      }
      .pickerStyle(.segmented)

      if clipping.meta == .dimmed {
        if let slider {
          slider($clipping.sliderDimmingAmount)
        } else {
          Slider(
            value: $clipping.sliderDimmingAmount,
            in: 0...1,
          ) {
            Text("Dimming")
          }
        }
      }
    }
    .onChange(of: clipping.activeDimmingAmount) { _, amount in
      if let amount { lastDimmingAmount = amount }
    }
  }
}

extension CanvasClippingControls {
  fileprivate var meta: Binding<CanvasClipping.Meta> {
    Binding {
      clipping.meta

    } set: { newMode in
      guard newMode != clipping.meta else { return }

      // Capture the live value in case the change observer has yet to run.
      if let amount = clipping.activeDimmingAmount { lastDimmingAmount = amount }

      switch newMode {
        case .clipped: self.clipping = .clipped
        case .dimmed: self.clipping = .dimmed(CGFloat(lastDimmingAmount))
        case .none: self.clipping = .none
      }
    }
  }
}

private extension CanvasClipping {
  var activeDimmingAmount: Double? {
    guard case .dimmed = self else { return nil }
    return normalisedDimmingAmount
  }

  var sliderDimmingAmount: Double {
    get { normalisedDimmingAmount }
    set {
      // A late slider write must not switch the mode back to dimmed.
      guard case .dimmed = self else { return }
      self = .dimmed(CGFloat(Self.normaliseDimmingAmount(newValue)))
    }
  }
}

extension CanvasClippingControls {
  /// Supplies a custom slider with a `0...1` binding to the active dimming amount.
  public init(
    _ clipping: Binding<CanvasClipping>,
    spacing: CGFloat = 10,
    @ViewBuilder slider: @escaping (Binding<Double>) -> SliderView,
  ) {
    self.init(clipping: clipping, spacing: spacing, slider: slider)
  }

  public init(
    _ clipping: Binding<CanvasClipping>,
    spacing: CGFloat = 10,
    @ViewBuilder slider: @escaping () -> SliderView,
  ) {
    let suppliedSlider = slider()
    self.init(clipping: clipping, spacing: spacing, slider: { _ in suppliedSlider })
  }
}

extension CanvasClippingControls where SliderView == EmptyView {
  public init(
    _ clipping: Binding<CanvasClipping>,
    spacing: CGFloat = 10,
  ) {
    self.init(clipping: clipping, spacing: spacing, slider: nil)
  }
}
