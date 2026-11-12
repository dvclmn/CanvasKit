//
//  Configuration+Palette.swift
//  CanvasKit
//
//  Created by Dave Coleman on 10/11/2026.
//

extension ToolConfiguration {
  /// The resolved layout for built-in or app-owned palettes.
  ///
  /// Unregistered tool IDs are omitted, and each tool appears at most once,
  /// at its first declared position. Resolve tool labels and behaviour with
  /// ``registeredTool(for:)``. Separators and actions retain their positions.
  public var paletteItems: [ToolPaletteItem] {
    let layout: [ToolPaletteItem]
    if let paletteLayout {
      layout = paletteLayout
    } else {
      guard !tools.isEmpty else { return [] }
      layout = defaultPaletteLayout()
    }

    var seen: Set<CanvasToolID> = []
    return layout.filter { item in
      guard case .tool(let id) = item else { return true }
      return containsTool(id) && seen.insert(id).inserted
    }
  }

  private func defaultPaletteLayout() -> [ToolPaletteItem] {
    tools.map { .tool($0.id) } + [.divider, .action(.resetZoomAndPan)]
  }

  /// A selection-only projection: omit actions and spacers, then remove
  /// separators that no longer separate two groups of tools.
  var pickerItems: [ToolPaletteItem] {
    var items: [ToolPaletteItem] = []
    for item in paletteItems {
      switch item {
        case .tool:
          items.append(item)
        case .divider:
          if let last = items.last, last != .divider {
            items.append(item)
          }
        case .spacer, .action:
          break
      }
    }
    if items.last == .divider {
      items.removeLast()
    }
    return items
  }

  var hasPaletteContent: Bool {
    paletteItems.contains { item in
      switch item {
        case .tool, .action: true
        case .divider, .spacer: false
      }
    }
  }
}
