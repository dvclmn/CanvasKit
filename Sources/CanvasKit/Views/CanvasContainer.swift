//
//  CanvasContainer.swift
//  CanvasKit
//
//  Created by Dave Coleman on 7/11/2026.
//

import SwiftUI

public struct CanvasContainer<Content: View>: View {

  let content: Content

  public init(
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.content = content()
  }

  public var body: some View {
    content

    CanvasContainer {
      
    }
  }
}

