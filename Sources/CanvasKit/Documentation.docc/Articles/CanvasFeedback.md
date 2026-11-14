# Canvas feedback and trackpad haptics

CanvasKit provides opt-in feedback triggers for zoom milestones, committed tool changes and app-defined conditions. Detection is separate from playback: use `onCanvasFeedback(_:isEnabled:perform:)` for a callback, or `canvasHapticFeedback(_:isEnabled:pattern:)` to ask macOS to play a trackpad haptic.

## Default haptics

Attach the modifier once to canvas content or a viewport overlay, just like the existing canvas event modifiers. A modifier outside `CanvasView` cannot read the canvas's environment.

```swift
CanvasView(size: documentSize, transform: $transform) {
  ArtworkView()
    .canvasHapticFeedback()
}
```

The defaults are `.zoom(1)` and `.fit()`, using AppKit's alignment pattern. The feature does not snap or otherwise change the transform. No new package dependency is required. Playback uses [AppKit's default performer](https://developer.apple.com/documentation/appkit/nshapticfeedbackmanager/defaultperformer), which selects feedback according to the current input device, accessibility settings and user preferences. Physical hardware is needed to assess how it feels.

Pass a user's preference to `isEnabled` and match the padding used by your Fit to View command:

```swift
ArtworkView()
  .canvasHapticFeedback(
    [.zoom(1), .fit(padding: 40)],
    isEnabled: preferences.canvasHaptics,
  )
```

The fit target is the unrotated artwork's fit **scale** in the safe viewport. It does not assert that panned artwork is centred or that rotated artwork fits. Targets outside the configured zoom range are silent; CanvasKit does not relabel a clamped scale as a successful fit.

## Callbacks and custom conditions

Use a callback when the app should decide how to respond:

```swift
ArtworkView()
  .onCanvasFeedback(.zoom(1)) { context in
    zoomIndicator.showActualSize(for: context.effectiveToolID)
  }
```

``CanvasFeedbackContext`` supplies the transform, logical canvas size, safe viewport size, zoom range, optional committed tool selection, effective tool ID and current interaction activity. Its `fitScale(padding:)` helper uses the same calculation as ``ZoomOperation``. The context is also available through `EnvironmentValues.canvasFeedbackContext` and is `nil` outside a canvas.

Custom conditions fire on a false-to-true transition. For example, this plays feedback when a Pan tool drag returns close to the origin:

```swift
ArtworkView()
  .canvasHapticFeedback([
    .when { context in
      context.effectiveToolID == .pan
        && context.interactionActivity.isDragActive
        && abs(context.transform.translation.width) < 2
        && abs(context.transform.translation.height) < 2
    }
  ])
```

Conditions should be pure and inexpensive. They are evaluated when canvas context changes, including changes made by the app; changing captured app state alone does not trigger evaluation. A condition can become true at the start of a gesture, so include any gating your interaction requires. Custom conditions have no automatic hysteresis: use built-in zoom triggers for zoom milestones.

`.toolChange` observes committed selection changes, including parent binding updates. It ignores initial selection and temporary overrides such as holding Space for Pan. To observe entering a temporary tool, use `.when { $0.effectiveToolID == .pan }` instead. These triggers are opt-in and are not part of the default zoom feedback.

## Delivery behaviour

- Initial appearance, reappearance and enabling feedback establish a silent baseline.
- Built-in zoom triggers require a transform change from CanvasKit's input pipeline. Programmatic Fit to View commands and restored document state are silent; apps can perform their own feedback as part of those explicit actions.
- Zoom triggers detect entering a small relative tolerance band or crossing a target between observed samples. The default tolerance is 0.5% of the target; feedback rearms after leaving twice that distance to suppress jitter. A large jump across the whole band rearms immediately.
- Fit geometry and zoom-range changes establish a new baseline without feedback.
- Multiple triggers in one playback modifier produce at most one tick per observed context update. Separate modifiers are independent, so install playback once per canvas.
- Delivery uses SwiftUI change observation, like the existing event modifiers. Monotonic zoom crossings survive coalesced updates, but a crossing and reversal entirely between observations can be missed. This is not a lossless raw-input callback API.

The detector is a value type owned by each modifier. Sharing the detector between callbacks and playback keeps crossing and rearming behaviour consistent without adding a second observable handler or changing ownership of the canvas transform.
