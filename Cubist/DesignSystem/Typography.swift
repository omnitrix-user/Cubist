//
//  Typography.swift
//  Cubist
//

import SwiftUI

/// SF Pro / SF Mono text styles. iOS maps system fonts to Display (≥20pt) and Text (<20pt) automatically.
enum CubistTypography {
    /// Timer numerals — SF Pro Display Black, 64pt.
    static let displayLarge = Font.system(size: 64, weight: .black)
    /// Page titles (e.g. "Today") — SF Pro Display Black, 40pt.
    static let displayMedium = Font.system(size: 40, weight: .black)
    /// Section headers — SF Pro Display Bold, 28pt.
    static let displaySmall = Font.system(size: 28, weight: .bold)
    /// SF Pro Text Semibold, 17pt.
    static let bodyLarge = Font.system(size: 17, weight: .semibold)
    /// SF Pro Text Regular, 17pt.
    static let body = Font.system(size: 17, weight: .regular)
    /// Section labels (e.g. "RECENT SESSIONS") — SF Pro Text Medium, 13pt, tracked. Uppercase by convention.
    static let caption = Font.system(size: 13, weight: .medium)
    /// Scramble strings — SF Mono Regular, 15pt.
    static let mono = Font.system(size: 15, weight: .regular, design: .monospaced)

    /// Letter spacing for `caption` styles.
    static let captionTracking: CGFloat = 0.6
}

extension Text {
    /// Applies caption font, tracking, and uppercase (section labels).
    func cubistCaption() -> some View {
        font(CubistTypography.caption)
            .tracking(CubistTypography.captionTracking)
            .textCase(.uppercase)
    }
}

extension View {
    func cubistCaptionStyle() -> some View {
        font(CubistTypography.caption)
            .tracking(CubistTypography.captionTracking)
            .textCase(.uppercase)
    }
}
