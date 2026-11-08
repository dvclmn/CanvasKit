//
//  CanvasInteractionTrace.swift
//  CanvasKit
//
//  Created by Dave Coleman on 8/11/2026.
//

import Foundation

/// Temporary, opt-in tracing across input, model, and view updates.
/// Set `CANVASKIT_TRACE_INTERACTIONS=1` in the app's scheme environment.
enum CanvasInteractionTrace {
  static func record(_ message: @autoclosure () -> String) {
    #if DEBUG
    guard isEnabled else { return }
    let mode = RunLoop.current.currentMode?.rawValue ?? "none"
    print("[CanvasKit \(ProcessInfo.processInfo.systemUptime) main=\(Thread.isMainThread) mode=\(mode)] \(message())")
    #endif
  }

  #if DEBUG
  private static let isEnabled =
    ProcessInfo.processInfo.environment["CANVASKIT_TRACE_INTERACTIONS"] == "1"
  #endif
}
