//
//  Colors.swift
//  Cubist
//

import SwiftUI

enum CubistTheme {
    static let background = Color(hex: 0x000000)
    static let surface = Color(hex: 0x0E0E0E)
    static let accent = Color(hex: 0xF5A623)
    /// 15% accent on black — icon container backgrounds.
    static let accentSubdued = accent.opacity(0.15)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)
    static let separator = Color.white.opacity(0.1)
}

private extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}
