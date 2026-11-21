//
//  ToolPaletteButton.swift
//  CanvasKit
//
//  Created by Dave Coleman on 21/11/2026.
//

import SwiftUI

struct ToolPaletteButton: View {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.toolPaletteConfiguration) private var toolPaletteConfiguration

  let title: String
  let systemImage: String
  let isSelected: Bool?
  let action: () -> Void

  init(
    _ title: String,
    systemImage: String,
    isSelected: Bool? = nil,
    action: @escaping () -> Void,
  ) {
    self.title = title
    self.systemImage = systemImage
    self.isSelected = isSelected
    self.action = action
  }

  var body: some View {

    Button {
      action()
    } label: {
      Label(title, systemImage: systemImage)
        .opacity(isEmphasised ? 1.0 : 0.8)

        .symbolVariant(isEmphasised ? .fill : .none)
        .symbolRenderingMode(.hierarchical)

        .frame(width: effectiveWidth, height: effectiveWidth)

        .background {
          if isEmphasised { Capsule() }
        }
        .opacity(isEnabled ? 1.0 : 0.45)
        .contentShape(.capsule)
        .labelStyle(.iconOnly)
    }
    .buttonStyle(.plain)
  }
}

extension ToolPaletteButton {
  private var isEmphasised: Bool { isSelected ?? false }
  private var effectiveWidth: CGFloat {
    toolPaletteConfiguration.width - (toolPaletteConfiguration.paddingH * 2)
  }
}
