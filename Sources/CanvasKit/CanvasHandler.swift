//
//  CanvasHandler.swift
//  CanvasKit
//
//  Created by Dave Coleman on 8/3/2026.
//

@_spi(Internal) private import CoreTools
import SwiftUI

@Observable
final class CanvasHandler {

  /// Absent when the caller supplies no tool configuration.
  let toolHandler: ToolHandler?
  var pointer: PointerState<ViewportSpace> = .init()
  private var pinch = PinchZoomComputation()
  private var pointerEventSequence: UInt64 = 0

  /// The rich interaction context retained to resolve the current pointer style.
  ///
  /// This is the most recently processed context whose payload and modifiers are
  /// useful to the effective tool. It is not an interaction history: ending a
  /// different interaction kind does not replace this context merely to record
  /// that lifecycle event. Use ``latestInteraction`` to observe the most recent
  /// interaction kind and phase.
  var pointerStyleContext: InteractionContext?

  /// The most recently observed accepted interaction lifecycle event.
  ///
  /// This compact diagnostic snapshot records only the interaction kind and
  /// phase. Unlike ``activeInteraction``, it retains terminal events such as
  /// an ended hover or cancelled drag after that kind has ceased to be active.
  /// Unlike ``pointerStyleContext``, it intentionally does not retain an
  /// interaction payload or modifier state.
  var latestInteraction: InteractionSnapshot = .none

  /// The current active interaction contexts, indexed by interaction kind.
  ///
  /// A context is present only while its phase is active. Terminal phases remove
  /// only their matching kind, allowing overlapping interactions, such as a
  /// pinch and hover, to remain independently represented. This is the source
  /// for ``activeInteraction``; it cannot represent the most recent completed
  /// interaction.
  private var activeContextsByKind: [Interaction.Kind: InteractionContext] = [:]

  /// Consumer-facing projection of the kinds currently active in the canvas.
  ///
  /// This stored value changes only when membership in ``activeContextsByKind``
  /// changes. Updates to an already-active context therefore do not republish
  /// per-event payload changes through the SwiftUI Environment.
  private(set) var canvasInteractionActivity: CanvasInteractionActivity = .none

  private(set) var artworkGeometry: ArtworkGeometry?
  private(set) var latestFeedbackInput: CanvasFeedbackInput?
  private(set) var feedbackTransformBaseline: UInt64 = 0
  private var feedbackInputSequence: UInt64 = 0
  private var isApplyingInputTransform = false

  var currentTransform: CanvasTransform = .identity {
    didSet {
      // An external transform write must not replay a retained input event.
      if oldValue != currentTransform {
        latestFeedbackInput = nil
        if !isApplyingInputTransform { feedbackTransformBaseline &+= 1 }
      }
    }
  }

  init(
    toolConfiguration: ToolConfiguration?,
    toolSelection: ToolSelection? = nil,
    currentTransform: CanvasTransform = .identity,
  ) {
    self.toolHandler = toolConfiguration.map { configuration in
      ToolHandler(
        configuration: configuration,
        selection: toolSelection ?? .init(configuration: configuration),
      )
    }
    self.currentTransform = currentTransform
  }
}

extension CanvasHandler {

  /// Routes magnification through the same tool and commit policy as other input.
  func processViewportPinch(
    _ event: ViewportPinchEvent,
    sensitivity: Double,
    modifiers: EventModifiers,
    zoomRange: ClosedRange<Double>,
  ) {
    if event.phase == .began {
      pinch = .init(startZoom: currentTransform.scale.clamped(to: zoomRange))
    }

    // The existing tool contract delivers movement as .changed and finishes
    // with the resolved scale, so release does not reapply raw magnification.
    let scale = event.phase == .ended
      ? currentTransform.scale
      : pinch.proposedZoom(
        magnification: event.magnification,
        sensitivity: sensitivity,
      )
    let committed = processInteraction(
      .pinch(scale: scale),
      phase: event.phase == .began ? .changed : event.phase,
      modifiers: modifiers,
      zoomRange: zoomRange,
    )
    if event.phase.isActive, let committed {
      pinch.reanchorIfLimited(
        proposal: scale, committed: committed.scale,
        magnification: event.magnification, in: zoomRange,
      )
    }
  }

  /// Processes one raw input update from CanvasKit's gesture modifiers.
  ///
  /// Global hover location is recorded independently of tool resolution so
  /// public observation does not disappear when a tool claims hover. A tool
  /// with a matching capability may still resolve that hover for its own
  /// canvas adjustment or pointer style.
  ///
  /// Claimed interactions are forwarded to the effective tool's
  /// ``CanvasTool/resolveInteraction(context:currentTransform:)`` method.
  ///
  /// Returns the committed transform when resolution produced a transform adjustment.
  @discardableResult
  func processInteraction(
    _ interaction: Interaction,
    phase: InteractionPhase,
    modifiers: EventModifiers,
    zoomRange: ClosedRange<Double>,
  ) -> CanvasTransform? {

    let unresolvedContext = InteractionContext(
      interaction: interaction,
      phase: phase,
      modifiers: modifiers,
    )

    guard let context = routedContext(for: unresolvedContext) else {
      return nil
    }

    recordAcceptedInteraction(context)

    let previousTransform = currentTransform
    let adjustment = resolvedAdjustment(for: context)
    let committedTransform = applyResolvedAdjustment(
      adjustment,
      zoomRange: zoomRange,
    )

    if let committedTransform,
      committedTransform != previousTransform,
      phase != .cancelled
    {
      feedbackInputSequence &+= 1
      latestFeedbackInput = .init(
        sequence: feedbackInputSequence,
        current: committedTransform,
      )
    }

    recordPublicPointerInput(from: context)
    return committedTransform

  }
}

extension CanvasHandler {
  private func recordAcceptedInteraction(
    _ context: InteractionContext
  ) {
    pointerStyleContext = context
    latestInteraction = .init(context: context)
    updateActiveInteraction(with: context)
  }

  private func resolvedAdjustment(
    for context: InteractionContext
  ) -> InteractionAdjustment? {
    CanvasInputResolver(
      context: context,
      effectiveTool: effectiveTool,
      transform: currentTransform,
    ).resolve()
  }

  private func applyResolvedAdjustment(
    _ adjustment: InteractionAdjustment?,
    zoomRange: ClosedRange<Double>,
  ) -> CanvasTransform? {
    guard let adjustment else { return nil }

    switch adjustment {
      case .transform(let update):
        var nextTransform = update.updatedState(currentTransform)
        nextTransform.scale = nextTransform.scale.clamped(to: zoomRange)

        isApplyingInputTransform = true
        currentTransform = nextTransform
        isApplyingInputTransform = false
        return nextTransform

      case .pointer(let update):
        applyPointerStateUpdate(update)
        return nil

    }
  }

  private func applyPointerStateUpdate(
    _ adjustment: PointerStateUpdate
  ) {
    switch adjustment {
      case .tap(let point): recordTap(at: point)
      case .hover: break  // Only physical hover input updates the observed location.
    }
  }

  private func recordPublicPointerInput(from context: InteractionContext) {
    switch context.interaction {
      case .hover(let location): pointer.hover = location
      case .drag(let payload): recordPublishedDrag(payload, phase: context.phase)
      default: break
    }
  }

  private func recordPublishedDrag(
    _ payload: PointerDragPayload,
    phase: InteractionPhase,
  ) {
    guard case .rect = payload else { return }

    guard
      let event = PointerDragSnapshot<ViewportSpace>(
        payload: payload,
        phase: phase,
        deliveryID: nextPointerEventDeliveryID(),
      )
    else { return }

    pointer.latestDrag = event
  }

  private func recordTap(at location: Point<ViewportSpace>) {
    pointer.tap = .init(
      location: location,
      deliveryID: nextPointerEventDeliveryID(),
    )
  }

  private func nextPointerEventDeliveryID() -> PointerEventDeliveryID {
    pointerEventSequence &+= 1
    return .init(sequence: pointerEventSequence)
  }

  /// Resolves tool meaning before state or public events are recorded.
  ///
  /// Tap and drag are admitted only when the effective tool has a matching
  /// capability. An active drag retains its initially matched capability so a
  /// modifier change cannot silently reinterpret the gesture halfway through.
  /// Global interactions remain eligible for CanvasKit default handling even
  /// when no tool capability matches.
  private func routedContext(
    for context: InteractionContext
  ) -> InteractionContext? {
    if context.interaction.kind == .drag,
      let activeCapability = activeContextsByKind[.drag]?.matchedCapability
    {
      return context.matching(activeCapability)
    }

    let resolvedContext = CanvasInputResolver(
      context: context,
      effectiveTool: effectiveTool,
      transform: currentTransform,
    ).resolvedContext()

    switch context.interaction.kind {
      case .tap, .drag:
        guard resolvedContext.matchedCapability != nil else { return nil }
      case .swipe, .pinch, .rotate, .hover:
        break
    }

    return resolvedContext
  }

  func endInteraction(
    _ kind: Interaction.Kind,
    phase: InteractionPhase,
    modifiers: EventModifiers,
  ) {
    latestInteraction = .init(kind: kind, phase: phase)
    setActiveContext(nil, for: kind)

    if let context = pointerStyleContext,
      context.interaction.kind == kind
    {
      pointerStyleContext =
        context
        .withPhase(phase)
        .withModifiers(modifiers)
    }

    if kind == .hover {
      pointer.hover = nil
    }

    if kind == .drag {
      finishPublishedDrag(with: phase)
    }
  }

  private func finishPublishedDrag(with phase: InteractionPhase) {
    guard phase.isTerminal,
      let event = pointer.latestDrag,
      event.phase.isActive
    else { return }

    pointer.latestDrag = event.withPhase(
      phase,
      deliveryID: nextPointerEventDeliveryID(),
    )
  }

  private func updateActiveInteraction(with context: InteractionContext) {
    let kind = context.interaction.kind
    setActiveContext(context.phase.isActive ? context : nil, for: kind)
  }

  private func setActiveContext(
    _ context: InteractionContext?,
    for kind: Interaction.Kind,
  ) {
    let wasActive = activeContextsByKind[kind] != nil
    activeContextsByKind[kind] = context

    guard wasActive != (context != nil) else { return }
    canvasInteractionActivity = .init(
      activeKinds: Set(activeContextsByKind.keys)
    )
  }
}

extension CanvasHandler {

  func coordinateSpaceMapper(in size: Size<CanvasSpace>?) -> CoordinateSpaceMapper? {
    artworkGeometry?.coordinateSpaceMapper(for: size)
  }

  func updateArtworkGeometry(_ geometry: ArtworkGeometry) {
    let wasNonUniform = artworkGeometry?.mapper.hasNonUniformScale ?? false
    artworkGeometry = geometry

    guard !wasNonUniform, let diagnostic = geometry.mapper.nonUniformScaleDiagnostic else { return }
    printTimestamped(diagnostic, timestampPosition: .leading)
  }

  var activeInteraction: ActiveInteraction {
    guard !activeContextsByKind.isEmpty else { return .none }
    return .init(contextsByKind: activeContextsByKind)
  }

  /// The runtime tool used to resolve canvas input right now.
  ///
  /// This includes transient overrides such as Space-held Pan. For the
  /// committed/base selection only, use `toolHandler?.committedTool`.
  var effectiveTool: any CanvasTool { toolHandler?.effectiveTool ?? SelectTool() }

  /// The committed selection synchronised with an optional parent binding.
  ///
  /// With no tool configuration, CanvasKit's fallback Select tool is the only
  /// valid committed selection.
  var committedToolSelection: ToolSelection {
    get { toolHandler?.selection ?? .default }
    set { toolHandler?.synchroniseCommittedSelection(newValue) }
  }

  var hasTools: Bool { toolHandler?.tools.isEmpty == false }

  var hasToolPaletteContent: Bool {
    toolHandler?.configuration.hasPaletteContent == true
  }

}

extension CanvasHandler {
  func updateModifiers(_ modifiers: EventModifiers) {
    toolHandler?.updateModifiers(modifiers)
    pointerStyleContext = pointerStyleContext?.withModifiers(modifiers)
    activeContextsByKind = activeContextsByKind.mapValues { context in
      context.withModifiers(modifiers)
    }
  }

  var pointerStyle: CanvasPointerStyle? {
    let context = activeContextsByKind[.drag] ?? pointerStyleContext
    guard let context else { return nil }

    let resolvedContext = CanvasInputResolver(
      context: context,
      effectiveTool: effectiveTool,
      transform: currentTransform,
    ).resolvedContext()

    return effectiveTool.resolvePointerStyle(context: resolvedContext)
  }

}
