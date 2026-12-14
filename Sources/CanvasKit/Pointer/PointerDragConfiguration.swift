//
//  PointerDragConfiguration.swift
//  CanvasKit
//
//  Created by Dave Coleman on 31/8/2026.
//

import Foundation

/// The drag behaviour and the distance required to begin tracking.
public struct PointerDragConfiguration: Sendable, Equatable {
  public let behaviour: PointerDragBehaviour
  public let minimumDistance: CGFloat

  public init(
    behaviour: PointerDragBehaviour = .marquee,
    minimumDistance: CGFloat = 5,
  ) {
    self.behaviour = behaviour
    self.minimumDistance = minimumDistance
  }

  @available(*, deprecated, message: "Use .marquee(showsOverlay:) for marquee drags and omit showsMarquee for continuous drags.")
  public init(
    behaviour: PointerDragBehaviour = .marquee,
    minimumDistance: CGFloat = 5,
    showsMarquee: Bool,
  ) {
    self.init(
      behaviour: behaviour.isMarquee ? .marquee(showsOverlay: showsMarquee) : behaviour,
      minimumDistance: minimumDistance,
    )
  }

  @available(*, deprecated, message: "Read the showsOverlay value of .marquee(showsOverlay:) instead.")
  public var showsMarquee: Bool {
    behaviour.showsMarquee
  }
}

extension PointerDragConfiguration {
  public static let marquee: Self = .init(behaviour: .marquee)
  public static let continuous: Self = .init(behaviour: .continuous(axes: .both))
}
