# Canvas Tools

Tools describe how CanvasKit should interpret selected interactions. They are not an exclusive mode machine: global viewport gestures and hover observation remain available, while tap and drag input are admitted only when the effective tool declares a matching ``ToolCapability``. See <doc:InputInteractions> for the full capture, routing, resolution, and observation pipeline.

CanvasKit includes three tools:

- ``SelectTool`` records selection taps and anchored drags, with an optional marquee outline.
- ``PanTool`` pans the viewport with pointer drag.
- ``ZoomTool`` zooms with pointer tap or vertical drag.

## Configuration

``ToolConfiguration`` is the durable value that describes the available tools, palette layout, keyboard bindings, and spring-load timing. CanvasKit captures it when a ``CanvasView`` establishes its internal handler; later changes to the initialiser argument do not reconfigure an existing view identity in this first-pass API.

```swift
let configuration = ToolConfiguration.default

CanvasView(
  size: documentSize,
  toolConfiguration: configuration
) {
  ArtworkView()
}
.toolPalette()
```

Omitting `toolConfiguration` leaves the canvas without a tool runtime: Select still provides fallback input handling, but there are no tool shortcuts or palette. Supplying a configuration creates the internal handler with a non-optional catalogue and committed selection. Without a selection binding, the first registered tool becomes the initial selection. An empty catalogue also falls back to Select and exposes no tool shortcuts; its palette is hidden unless an explicit layout includes an action.

By default, `V`, `H`, and `Z` are sticky shortcuts for Select, Pan, and Zoom. Space is a hold shortcut that temporarily spring-loads Pan while the key is held.

## Disabling palette buttons

Pass a set of tool IDs to `toolPalette(disabledTools:)` to keep those tools visible in the palette while preventing clicks. Derive the set from your view's state so availability updates as the condition changes.

```swift
CanvasView(toolConfiguration: configuration) {
  ArtworkView()
}
.toolPalette(disabledTools: currentLayerIsLocked ? [.brush] : [])
```

Here, `.brush` is the ID of an app-defined tool registered in `configuration`. The setting applies to the built-in palette buttons. A disabled button can still indicate the active tool if a shortcut or another control selected it, or if it was already active.

## Declaring a palette with a builder

Use ``ToolsBuilder`` to initialise the catalogue and its presentation together. ``Tools`` is a type alias for ``ToolConfiguration``, so `Tools { ... }` and `ToolConfiguration { ... }` create the same value. No immediately invoked outer closure is needed.

For an app-defined `BrushTool`, start with the built-in group:

```swift
let toolConfiguration = Tools {
  DefaultTools()
  Divider()
  BrushTool()
  Divider()
  ResetZoomAndPan()

  ToolBinding(.init("b", modifiers: []), target: .brush, mode: .sticky)
}
```

Or place every tool individually:

```swift
let toolConfiguration = Tools {
  SelectTool()
  BrushTool()
  Divider()
  PanTool()
  ZoomTool()
  Divider()
  ResetZoomAndPan()

  ToolBinding(.init("b", modifiers: []), target: .brush, mode: .sticky)
}
```

Each tool expression both registers the tool and inserts its button at that position. The first registered tool is the initial selection. Repeated tool IDs keep the first position and use the final tool value, allowing `DefaultTools()` followed by `SelectTool(showsMarquee: false)` to customise Select in place.

The builder accepts these entries:

| Entry | Effect |
| --- | --- |
| Any `CanvasTool` | Registers a selectable tool and places its button. |
| `DefaultTools()` | Inserts Select, Pan and Zoom, in that order. |
| SwiftUI `Divider()` | Separates groups of controls. |
| SwiftUI `Spacer(minLength:)` | Adds flexible vertical space in the palette, preserving the optional minimum length. A spacer can expand the palette to the available height. |
| `ResetZoomAndPan()` | Adds the existing viewfinder button: resets scale to 100% and translation to zero, preserving rotation and tool selection. It does not zoom to fit. |
| `ToolBinding(...)` | Appends a keyboard binding without adding a visible item. |

The builder describes the entire palette: no separator or reset button is appended automatically. Existing `.default`, `.defaults(registering:)` and array-based initialisers retain their standard palette, including the final reset button. Default keyboard bindings are retained by both styles of initialiser; bindings targeting absent tools remain inactive. Pass `Tools(bindings: []) { ... }` to supply only the bindings declared in the body. Body bindings are appended, so earlier bindings still win equal-precedence shortcut conflicts.

`if`, `if`/`else`, availability checks and `for` loops are supported. A helper annotated `@ToolsBuilder` can return ``ToolContent`` to compose reusable groups. `Divider` and `Spacer` are interpreted as layout descriptions; arbitrary SwiftUI views and view modifiers are not accepted in this first pass.

``ToolPicker`` uses the same tool order and passes dividers to the native SwiftUI picker. The chosen picker style determines whether separators are visible. It omits spacers and action buttons, and removes leading, trailing and repeated separators from that selection-only layout. Use the palette for commands such as reset, which must not become selectable tool values.

For app-owned palettes, read ``ToolConfiguration/paletteItems`` and resolve each `.tool(id)` using ``ToolConfiguration/registeredTool(for:)``. The value-only layout keeps configuration independent of view storage and runtime selection. ``ToolConfiguration/paletteLayout`` is `nil` for the standard layout, or an explicit array for builder configurations. An explicit layout remains independent of later catalogue mutations: registering another tool makes it available to shortcuts, but displaying it requires adding its ID to the layout. Missing tool IDs and repeated tool entries are filtered when resolving `paletteItems`; intentional separators and actions remain. Set `paletteLayout` to `nil` to restore the standard layout, or `[]` to hide all palette items. These mutations affect the configuration value; they do not reconfigure an existing `CanvasView` identity.

## Parent-owned committed selection

Pass a `Binding<ToolSelection>` when a parent view, menu, or custom toolbar owns the durable tool choice.

```swift
@State private var toolSelection = ToolSelection.default

CanvasView(
  size: documentSize,
  toolConfiguration: .default,
  toolSelection: $toolSelection
) {
  ArtworkView()
}
```

The binding has four explicit ownership rules:

1. The binding supplies the initial committed id. CanvasKit normalises an id that is absent from the initial catalogue to ``ToolConfiguration/defaultToolID`` (or Select for an empty catalogue) and writes the repaired value back.
2. Later parent writes update the committed tool, while built-in palette choices and committing keyboard shortcuts update the parent binding.
3. Key-held and spring-loaded overrides remain internal runtime state. They change the tool used to resolve input but never rewrite `ToolSelection`.
4. If the parent changes selection during an override, that override remains effective until release and then reveals the new committed tool.

With no `toolConfiguration`, Select is CanvasKit's only valid fallback selection. The binding reports committed selection only; canvas content and viewport overlays can read `EnvironmentValues.canvasEffectiveToolID` for the currently effective tool, including transient overrides.

## Custom tools

Create a tool by conforming to ``CanvasTool`` and declaring the interactions it claims.

```swift
extension CanvasToolID {
  static let brush = Self("brush")
}

struct BrushTool: CanvasTool {
  let id: CanvasToolID = .brush
  let name = "Brush"
  let icon = "paintbrush"

  var dragConfiguration: PointerDragConfiguration { .continuous }

  var inputCapabilities: [ToolCapability] {
    [ToolCapability(interaction: .drag, intent: .custom)]
  }

  func resolvePointerStyle(
    context: InteractionContext
  ) -> CanvasPointerStyle {
    .default
  }

  func resolveInteraction(
    context: InteractionContext,
    currentTransform: CanvasTransform
  ) -> ToolResolution {
    .consumed
  }
}
```

Register custom tools by building a configuration. Reusing a built-in ``CanvasToolID`` replaces that tool while keeping shortcuts and selection identity stable.

```swift
let configuration = ToolConfiguration(
  tools: [
    SelectTool(),
    PanTool(),
    ZoomTool(),
    BrushTool(),
  ],
  bindings: ToolBinding.defaultBindings() + [
    ToolBinding(
      KeyboardShortcut("b", modifiers: []),
      target: .brush,
      mode: .sticky
    ),
  ]
)
```

When extending or customising the default catalogue, use ``ToolConfiguration/defaults(registering:)``. It retains CanvasKit's default tools, bindings, and spring-load delay; a matching tool id replaces the built-in tool in place.

To keep Select's drag lifecycle while hiding CanvasKit's transient outline, replace only the default Select tool with a configured instance:

```swift
let configuration = ToolConfiguration.defaults(
  registering: [
    SelectTool(showsMarquee: false),
  ]
)
```

Pan and Zoom remain registered, and the drag still has a ``InteractionIntent/select`` intent and still publishes `onCanvasDrag`; only CanvasKit's overlay is disabled.

## Capabilities and resolved intent

Each capability combines a physical ``Interaction.Kind``, an ``InteractionIntent``, and optional required modifiers. CanvasKit selects the most specific matching capability and exposes it as ``InteractionContext/matchedCapability`` when it calls the tool. Read ``InteractionContext/intent`` when one physical interaction can mean several things.

Capability modifiers are requirements, not an exact modifier set. An Option capability matches Option+Shift, while an Option+Shift capability is more specific and wins when both are declared. Declaration order breaks ties between equally specific capabilities.

For an active drag, CanvasKit retains the capability chosen at the start. The context’s current modifiers can still change, but the drag does not switch intent halfway through.

## Resolution results

Return `.handled(...)` when the tool requests a CanvasKit-owned pointer or transform adjustment. Return ``ToolResolution/consumed`` when the tool claims the interaction without requesting such a mutation. Return ``ToolResolution/passthrough`` when CanvasKit should continue to its default behaviour.

`.consumed` is especially useful for event-oriented tools. ``SelectTool`` consumes marquee drag input without storing a rectangle through ``PointerStateUpdate`` because CanvasKit independently publishes the richer ``CanvasDragEvent`` lifecycle.

## Pointer style

Tools return ``CanvasPointerStyle`` rather than SwiftUI's native `PointerStyle`. That keeps the public tool API available to CanvasKit's supported platform range while still allowing CanvasKit to apply native pointer styles where the operating system supports them.

On macOS 15 and later, ``CanvasView`` maps the resolved ``CanvasPointerStyle`` to SwiftUI's native pointer style support. On macOS 14, SwiftUI does not expose that API, so CanvasKit leaves cursor mutation to the app. Pass a `pointerStyle` binding to ``CanvasView`` if the app needs to bridge the semantic style into its own AppKit compatibility layer.

## Custom input capture

Read `@Environment(\.canvasEffectiveToolID)` in a child view supplied as canvas content or a viewport overlay when an app supplies input through another system, such as trackpad touch capture. Enable that input only while the effective ID matches the custom tool. Reading only `ToolSelection.committedToolID` would leave drawing enabled during a Space-held Pan override and would miss a temporarily held Brush shortcut.

The environment value is `nil` outside a canvas and `.select` in a canvas without a tool catalogue. It is an observation of runtime state, not a second selection binding. The parent of `CanvasView` does not receive it; extract the input overlay into a child view so its environment lookup occurs inside the canvas. Finish or cancel outstanding input when capture is disabled, because a removed capture view may no longer deliver terminal events.
