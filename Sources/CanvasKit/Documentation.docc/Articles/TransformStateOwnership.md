# Transform State Ownership

CanvasKit can own the transform locally or use a binding to the transform owned by your app.

## Internal ownership

Omit the binding to give ``CanvasView`` its own local ``CanvasTransform``, initially the identity transform.

```swift
CanvasView(size: documentSize) {
  ArtworkView()
}
```

## External ownership

Pass a binding when the transform belongs to document state, undo/redo, inspector UI, or another part of your app. CanvasKit reads the current transform from that binding and writes gesture updates directly to it.

```swift
@State private var transform = CanvasTransform()

CanvasView(
  size: documentSize,
  transform: $transform
) {
  ArtworkView()
}
```

Keep the transform above a conditional canvas subtree to preserve the viewport when the canvas is removed and recreated.

External ownership is useful for programmatic operations:

```swift
Button("Reset View") {
  transform.reset()
}
```

## Coordinate mapping

Pass `coordinateSpaceMapper` when app code needs to convert viewport-space
values into canvas-space values outside the canvas view hierarchy.

```swift
@State private var mapper: CoordinateSpaceMapper?

CanvasView(
  size: documentSize,
  transform: $transform,
  coordinateSpaceMapper: $mapper
) {
  ArtworkView()
}
```

The mapper becomes non-`nil` once SwiftUI has resolved the artwork frame. It is
cleared when the canvas disappears.

Descendant views can also read the same mapper from the
`canvasCoordinateSpaceMapper` environment value.
