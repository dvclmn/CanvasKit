//
//  ToolsBuilder.swift
//  CanvasKit
//
//  Created by Dave Coleman on 10/11/2026.
//

import SwiftUI

/// The value assembled by ``ToolsBuilder`` before creating a configuration.
///
/// Return this from a `@ToolsBuilder` function to share a group of tools,
/// layout items and bindings between configurations.
public struct ToolContent: Sendable {
  var tools: [any CanvasTool] = []
  var paletteItems: [ToolPaletteItem] = []
  var bindings: [ToolBinding] = []
}

/// Declares a tool catalogue and palette layout in source order.
///
/// Accepts any ``CanvasTool``, ``DefaultTools``, SwiftUI's unmodified `Divider`
/// and `Spacer`, ``ResetZoomAndPan``, and ``ToolBinding``. Bindings add no
/// visual item. Arbitrary SwiftUI views and view modifiers are not supported.
@resultBuilder
public enum ToolsBuilder {
  public static func buildExpression(_ tool: any CanvasTool) -> ToolContent {
    ToolContent(tools: [tool], paletteItems: [.tool(tool.id)])
  }

  public static func buildExpression(_ defaults: DefaultTools) -> ToolContent {
    let tools: [any CanvasTool] = .defaultTools
    return ToolContent(tools: tools, paletteItems: tools.map { .tool($0.id) })
  }

  public static func buildExpression(_ divider: Divider) -> ToolContent {
    ToolContent(paletteItems: [.divider])
  }

  public static func buildExpression(_ spacer: Spacer) -> ToolContent {
    ToolContent(paletteItems: [.spacer(minLength: spacer.minLength)])
  }

  public static func buildExpression(_ action: ResetZoomAndPan) -> ToolContent {
    ToolContent(paletteItems: [.action(.resetZoomAndPan)])
  }

  public static func buildExpression(_ binding: ToolBinding) -> ToolContent {
    ToolContent(bindings: [binding])
  }

  public static func buildExpression(_ content: ToolContent) -> ToolContent {
    content
  }

  public static func buildBlock(_ components: ToolContent...) -> ToolContent {
    buildArray(components)
  }

  public static func buildOptional(_ component: ToolContent?) -> ToolContent {
    component ?? ToolContent()
  }

  public static func buildEither(first component: ToolContent) -> ToolContent {
    component
  }

  public static func buildEither(second component: ToolContent) -> ToolContent {
    component
  }

  public static func buildArray(_ components: [ToolContent]) -> ToolContent {
    ToolContent(
      tools: components.flatMap(\.tools),
      paletteItems: components.flatMap(\.paletteItems),
      bindings: components.flatMap(\.bindings)
    )
  }

  public static func buildLimitedAvailability(_ component: ToolContent) -> ToolContent {
    component
  }
}

extension ToolConfiguration {
  /// Creates a configuration whose palette follows the builder's source order.
  ///
  /// Tools are registered as they appear. Repeated IDs keep their first
  /// position and use the last tool value, just like the array initialiser.
  /// The first registered tool remains the default selection.
  ///
  /// The builder describes the complete palette: add ``ResetZoomAndPan``
  /// explicitly when wanted. `DefaultTools()` inserts only the three tools.
  /// Bindings declared in the body are appended to the `bindings` argument,
  /// which defaults to CanvasKit's shortcuts. Pass `bindings: []` to supply
  /// only your own shortcuts.
  public init(
    bindings: [ToolBinding] = ToolBinding.defaultBindings(),
    springLoadDelay: TimeInterval = 0.15,
    @ToolsBuilder content: () -> ToolContent
  ) {
    let content = content()
    self.init(
      tools: content.tools,
      bindings: bindings + content.bindings,
      springLoadDelay: springLoadDelay
    )
    self.paletteLayout = content.paletteItems
  }
}
