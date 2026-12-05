//
//  CanvasToolPalette.swift
//  CanvasKit
//
//  Created by Dave Coleman on 24/4/2026.
//

import SwiftUI
private import ViewTools

/// The standard capsule and vertical layout for canvas palette controls.
public struct CanvasToolPalette<Content: View>: View {
  @Environment(\.toolPaletteConfiguration) private var configuration

  private let content: Content

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  public var body: some View {
    VStack(spacing: 0) {
      content
    }
    .padding(.vertical, configuration.paddingH)
    .padding(.horizontal, configuration.paddingH)
    .frame(width: configuration.width)
    .glassEffectCompatible(configuration.glass, in: .capsule)

    // Padding separating tools from the edge of the app window
    .padding()
    .font(.title2)
  }
}

/// The registered canvas tools and palette commands, in their configured order.
public struct RegisteredCanvasTools: View {
  @Environment(CanvasHandler.self) private var store: CanvasHandler?
  @Environment(\.canvasTransform) private var transform
  @Environment(\.disabledPaletteTools) private var disabledTools

  public init() {}

  public var body: some View {
    if let store, let toolHandler = store.toolHandler {
      ForEach(Array(toolHandler.configuration.paletteItems.enumerated()), id: \.offset) { _, item in
        switch item {
          case .tool(let id):
            if let tool = toolHandler.registeredTool(for: id) {
              ToolButton(tool, handler: toolHandler)
            }
          case .divider:
            PaletteDivider()
          case .spacer(let minLength):
            Spacer(minLength: minLength)
          case .action(let action):
            ActionButton(action)
        }
      }
    }
  }
}

extension RegisteredCanvasTools {
  private func PaletteDivider() -> some View {
    Divider().padding(.vertical, 4)
  }

  private func toolDisplayName(_ tool: any CanvasTool, handler: ToolHandler) -> String {
    let shortcut = handler.shortcut(for: tool.id)
    let shortcutString = shortcut?.displayString(
      keyStyle: .symbolLiteral,
      modifierStyle: .symbolLiteral,
    )

    return shortcutString.map {
      tool.name + " (\($0))"
    } ?? tool.name

  }

  @ViewBuilder
  private func ToolButton(
    _ tool: any CanvasTool,
    handler: ToolHandler,
  ) -> some View {
    let isActive = handler.isActive(id: tool.id)
    ToolPaletteButton(
      tool.name,
      systemImage: tool.icon,
      isSelected: isActive,
    ) {
      handler.setCommittedTool(id: tool.id)
    }
    .disabled(disabledTools.contains(tool.id))
    .help(toolDisplayName(tool, handler: handler))
  }

  @ViewBuilder
  private func ActionButton(_ action: ToolPaletteAction) -> some View {
    switch action {
      case .resetZoomAndPan:

        ToolPaletteButton(
          "Re-centre artwork",
          systemImage: "viewfinder",
        ) {
          var centred = transform.wrappedValue
          centred.scale = 1
          centred.translation = .zero
          transform.wrappedValue = centred
        }
        .help("Reset zoom and pan")

    }
  }
}
