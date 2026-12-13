# Zoom Behaviour

CanvasKit provides multiple ways to adjust zoom, supporting gestures and tools for smooth, predictable scaling. This article explains each supported zoom interaction and how zoom values are managed.

CanvasKit has three gesture and tool zoom paths:

- Pinch gestures.
- Option-swipe gestures.
- The built-in ``ZoomTool``.

These input paths clamp committed zoom values to the current `zoomRange`. Direct writes to ``CanvasTransform/scale`` bypass that clamp.

## Programmatic transforms

Use ``CanvasTransform/zoomIn(by:zoomRange:)`` and ``CanvasTransform/zoomOut(by:zoomRange:)`` for toolbar buttons or keyboard commands. Supply the same range you configure with `canvasZoomRange(_:)`. The commands multiply or divide by the same factor, clamp the result and preserve translation and rotation.

```swift
Button("Zoom In") {
  transform.zoomIn(zoomRange: zoomRange)
}

Button("Zoom Out") {
  transform.zoomOut(zoomRange: zoomRange)
}
```

Use ``CanvasTransform/zoom(to:zoomRange:)`` for a fixed percentage. It clamps the requested scale and preserves translation and rotation. For example, `transform.zoom(to: 1, zoomRange: zoomRange)` sets actual size when the range includes 100%. Use ``CanvasZoomPresets/standard`` for a ready-made list of scale values and filter the list to the canvas's range when presenting choices.

``ZoomOperation`` resolves fit and fill scales from known canvas and viewport measurements without reading or changing canvas state. ``CanvasTransform/fitted(canvasSize:in:padding:zoomRange:)`` turns that scale into a reset transform: its translation and rotation are zero. Use it for an explicit command such as Fit to View, rather than as a scale-only adjustment to the user's current viewport.

CanvasKit supplies the calculation only. Your app decides when fitting is appropriate, owns the transform binding, and provides both visual padding and zoom-range policy.

```swift
@State private var transform = CanvasTransform()

Button("Fit to View") {
  guard let fitted = CanvasTransform.fitted(
    canvasSize: documentCanvasSize,
    in: viewportSize,
    padding: 24,
    zoomRange: 0.1...10,
  ) else { return }

  transform = fitted
}
```

Here `documentCanvasSize` is a ``Size`` in ``CanvasSpace`` and `viewportSize` is a ``Size`` in ``ViewportSpace``. The resolver returns `nil` when its geometry, padding, or zoom range is unusable, so a command can remain unavailable until measurements are valid.

## Displaying zoom

Outside the canvas, format `transform.effectiveScale(in: zoomRange)` with StringTools’ `displayString(.percent)`. Inside the canvas, read the same scale from the `zoomClamped` environment value. Changing the range updates the rendered scale and the readout while preserving the raw scale in the transform. A scale of `1.0` displays as 100%, and `2.0` displays as 200%. The zoom range determines the allowed scales and which presets to offer.

## Menu bar commands

On macOS, add ``CanvasZoomCommands`` to the scene's commands to offer Zoom In, Zoom Out, Actual Size and preset scales in the View menu. Each window publishes the binding it already passes to ``CanvasView``, along with the same zoom range. For a window with several canvases, publish the binding for the canvas that should receive the commands.

```swift
struct CanvasWindow: View {
  @State private var transform = CanvasTransform()
  private let zoomRange = 0.2...10.0

  var body: some View {
    CanvasView(transform: $transform) {
      ArtworkView()
    }
    .canvasZoomRange(zoomRange)
    .canvasZoomCommandTarget($transform, zoomRange: zoomRange)
  }
}

// In the app's scene:
WindowGroup {
  CanvasWindow()
}
.commands {
  CanvasZoomCommands()
}
```

## Zoom focus

In ``CanvasView``, Option-swipe keeps the artwork under the initial pointer location fixed. The Zoom tool uses the click location for both click directions and the original mouse-down location throughout a drag. A pinch uses the start location supplied by SwiftUI’s `MagnifyGesture`.

CanvasKit commits scale and translation together. For example, doubling the scale around a point 50 points to the right of the artwork’s current centre would move that point another 50 points right. CanvasKit moves the artwork 50 points left to compensate. The calculation uses the visible scale before and after clamping, so continued input at a zoom limit cannot move the artwork.

This applies to scale adjustments from tools handling those gestures too. Programmatic scale changes and the standalone `onPinchGesture` modifier retain their existing behaviour.

## Pinch zoom

Pinch gestures are backed by SwiftUI `MagnifyGesture`. CanvasKit tracks the gesture start zoom, converts magnification into a proposed absolute zoom, then commits the resolved value. Once the zoom reaches either range limit, further movement past that limit resets the magnification baseline while keeping the spatial focus fixed. The first sample in the opposite direction moves the canvas away from the limit.

`zoomSensitivity(_:)` controls the response curve on a `0...1` scale. Lower values are gentler; higher values cover more zoom range per gesture.

### Proposal and resolution

``ZoomProposal`` is analogous to a SwiftUI layout proposal in one useful respect: it is a candidate offered to another policy boundary, not a command or a second source of truth. The analogy stops there; `ZoomProposal` is a CanvasKit interaction value and is unrelated to SwiftUI's layout protocol.

Use the binding overload when an external model owns zoom. The binding supplies the initial value, receives committed gesture values, and can change the zoom programmatically while no pinch is active.

```swift
ArtworkView()
  .onPinchGesture(zoom: $zoom) { proposal in
    proposal.proposedZoom
  }
```

Use the internally owned overload when the modifier should retain the working zoom itself. `initialZoom` is only the seed for the first gesture; the resolver's returned value becomes the basis for subsequent updates.

```swift
ArtworkView()
  .onPinchGesture(initialZoom: 1) { proposal in
    analytics.record(proposal)
    return proposal.proposedZoom
  }
```

The resolver runs before CanvasKit's final `zoomRange` clamp. It may accept `proposal.proposedZoom` unchanged or replace it with an app-specific value.

### Binding conflict policy

The external binding is authoritative when the modifier appears and whenever no pinch is active. An active pinch temporarily owns the working zoom so a concurrent programmatic binding write cannot reset the gesture halfway through. CanvasKit therefore does not adopt external changes received during an active pinch; the next resolved gesture value may overwrite such a change. Disable the pinch before performing a programmatic update when that update must interrupt an active gesture.

For non-zoom mappings, ``SwiftUI/View/onViewportPinch(isEnabled:perform:)`` exposes neutral start-relative and incremental magnification without applying CanvasKit's zoom sensitivity or range policy.

```swift
CanvasView(size: documentSize) {
  ArtworkView()
}
.zoomRange(0.1...12)
.zoomSensitivity(0.4)
```
