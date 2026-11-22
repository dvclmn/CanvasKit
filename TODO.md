# CanvasKit Todo

## General
- [ ] Improve pointer style, is currently very inconsistent. Sometimes getting applied only after some interaction?
- [ ] Canvas **anchor** things aren’t implemented properly just yet. See codex://threads/01a199b5-79ee-76a3-8a67-0bf5b96ed1d3
- [ ] Expose an `onChange` for tool changes, so the user can respond to a tool change
  - [ ] Like how I wanted to turn off drawing mode when going from B for brush mode, to V for select in Paperbark
- [ ] Implement simple drag and drop to open up / edit images etc, for demo app
- [ ] ToolCapability.matches supports modifier-aware capabilities, but InteractionModifiers.swift (line 103) only enables tap/drag/hover by interaction kind, ignoring capability modifiers. That is not wrong, but it means the runtime gating is broader than the declared capability contract.
- [ ] Work out `InteractionContext` public API
- [ ] If modifiers like `onCanvasDrag` need to be used only *inside* CanvasView, how does CanvasKit communicate violations? Shouldn’t hard crash. Just do nothing? How does SwiftUI handle this kind of thing?
- [ ] Currently a big issue where e.g. `onCanvasDrag` etc modifiers don’t get the Env values they expect
- [ ] Reconsider whether CanvasState is needed, or just going back to TransformState (thought I needed artworkFrame to be reachable by users, but maybe I don’t)
- [ ] Work out flow between CanvasKit and BasePrimitives: [[Thinking through how to share code between CanvasKit and BasePrimitives]]
- [ ] **How to make sure users set up required state like Modifier keys**, any Viewport rect capture etc. Stuff that I do in projects without thinking, but will actually need to be done by users or things won’t work. *OR*, I need to build it in such a way that these dependancies are way clearer, not needed, etc.
  - [ ] Watch Modifier Keys
  - [ ] If the user passes in their own TransformState
- [ ] Pointer style is updated with a cadence based on Tool/transform changes, but needs to be updated e.g. on modifier change as well. Currently, Zoom with / without Option held (for example) doesn’t update
- [ ] (Maybe) Allow Tools to actually still be active even when a user doesn’t explicitly pass in control. Maybe more opt-out, rather than opt-in? So they could still press shortcut H for pan? Aka default functionality out of the box?
- [ ] Sort out how and where state is initialised, for CanvasHandler and ToolHandler
- [ ] Complete basic Documentation catalogue 
- [ ] Complete basic suite of tests
- [ ] Determine whether `isGestureStart` is actually useful in `ZoomGestureEvent` and `DragGestureEvent`
- [ ] Improve handling of `drawsMarqueeRect` — trying to lighten the init(s) for pointer drag modifier
- [ ] In future, consider support for a Tool to declare a specific behaviour for a Gesture type. Such as a pinch to adjust a selection dimensions or a rotate Gesture for rotation, etc.
- [x] Totally rethink exactly what the user ought to provide to CanvasKit for tool handling. Current `ToolHandler` is far too complex and internal feeling
- [x] PanTool has `print("Not sure if this is right?")` for case `rect`
- [x] There are a lot of lengthy extensions on `CanvasHandler`, see if some of this can be moved to the respective types/domains


## Zoom
- [ ] Have canvas anchor properly around a zoom origin point. This applies both to pinch gesture origin and location of Zoom tool tap on viewport
- [ ] Zoom range (sanitise with min lower bound of `0.05`, or something like that)
- [ ] Find all usages of zoom, clamped zoom, zoom range, and make sure the logic all makes sense
- [ ] If zoom is edited via Zoom Tool clicks in and out, this new zoom state isn’t getting to onPinchGesture, so subsequent pinches result in zoom jumps
