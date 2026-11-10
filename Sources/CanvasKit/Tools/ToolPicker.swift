//
//  ToolPicker.swift
//  CanvasKit
//
//  Created by Dave Coleman on 2/11/2026.
//

import SwiftUI

/// A native selection picker using the configuration's palette order.
///
/// Dividers are supplied to SwiftUI, whose picker style determines their
/// appearance. Spacers and actions belong to the palette and are omitted here.
public struct ToolPicker: View {
  @Binding var selection: ToolSelection
  let configuration: ToolConfiguration

  public init(
    selection: Binding<ToolSelection>,
    configuration: ToolConfiguration,
  ) {
    self._selection = selection
    self.configuration = configuration
  }

  public var body: some View {

    Picker("Tools", selection: $selection) {
      ForEach(Array(configuration.pickerItems.enumerated()), id: \.offset) { _, item in
        switch item {
          case .tool(let id):
            if let tool = configuration.registeredTool(for: id) {
              Label(tool.name, systemImage: tool.icon)
                .tag(ToolSelection(id: tool.id))
                .keyboardShortcut(configuration.shortcut(for: tool.id))
            }
          case .divider:
            Divider()
          case .spacer, .action:
            EmptyView()
        }
      }
    }

  }
}
