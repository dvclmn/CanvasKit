//
//  Tools.swift
//  CanvasKit
//
//  Created by Dave Coleman on 9/5/2026.
//

/// A concise name for the tool configuration value, including builder syntax.
///
/// `Tools { SelectTool(); PanTool(); ZoomTool() }` creates a
/// ``ToolConfiguration`` directly. Configuration describes the supported tools
/// and palette layout; the internal handler owns runtime selection and overrides.
public typealias Tools = ToolConfiguration
