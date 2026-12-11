//
//  CanvasClippingControl.swift
//  CanvasKit
//
//  Created by Dave Coleman on 5/5/2026.
//

import SwiftUI
private import ViewTools

public struct CanvasClippingControls<SliderView: View>: View {

  //  @Environment(\.frameWidth) private var frameWidth

  @State private var lastDimmingAmount: Double

  @Binding private var clipping: CanvasClipping
  private let spacing: CGFloat
  private let slider: SliderView
  private let hasSuppliedSlider: Bool

  private init(
    clipping: Binding<CanvasClipping>,
    spacing: CGFloat = 10,
    hasSuppliedSlider: Bool,
    @ViewBuilder slider: @escaping () -> SliderView,
  ) {
    self._clipping = clipping
    self.spacing = spacing
    self.slider = slider()
    self.hasSuppliedSlider = hasSuppliedSlider

    let dimming = clipping.wrappedValue.preferredDimmingAmount(
      fallback: CanvasClipping.defaultDimmingAmount
    )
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
        if hasSuppliedSlider {
          slider
        } else {
          Slider(
            value: dimmingAmount,
            in: 0...1,
          ) {
            Text("Dimming")
          }
        }
      }
    }
    .onChange(of: clipping) { _, newValue in
      guard case .dimmed = newValue else { return }
      lastDimmingAmount = newValue.normalisedDimmingAmount
    }
  }
}

extension CanvasClippingControls {
  fileprivate var meta: Binding<CanvasClipping.Meta> {
    Binding {
      clipping.meta

    } set: { newMode in
      switch newMode {
        case .clipped: self.clipping = .clipped
        case .dimmed: self.clipping = .dimmed(CGFloat(lastDimmingAmount))
        case .none: self.clipping = .none
      }
    }
  }

  fileprivate var dimmingAmount: Binding<Double> {
    Binding {
      clipping.preferredDimmingAmount(fallback: lastDimmingAmount)
    } set: { newValue in
      let normalisedValue = CanvasClipping.normaliseDimmingAmount(newValue)
      lastDimmingAmount = normalisedValue
      clipping = .dimmed(CGFloat(normalisedValue))
    }
  }
}

extension CanvasClipping {
  fileprivate func preferredDimmingAmount(fallback: Double) -> Double {
    guard case .dimmed = self else { return fallback }
    return normalisedDimmingAmount
  }
}

extension CanvasClippingControls {
  public init(
    _ clipping: Binding<CanvasClipping>,
    spacing: CGFloat = 10,
    @ViewBuilder slider: @escaping () -> SliderView,
  ) {
    self.init(
      clipping: clipping,
      spacing: spacing,
      hasSuppliedSlider: false,
      slider: slider,
    )
  }
}

extension CanvasClippingControls where SliderView == EmptyView {
  public init(
    _ clipping: Binding<CanvasClipping>,
    spacing: CGFloat = 10,
  ) {
    self.init(
      clipping: clipping,
      spacing: spacing,
      hasSuppliedSlider: false,
      slider: { EmptyView() },
    )
  }
}
