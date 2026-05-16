//
//  CubistCard.swift
//  Cubist
//

import SwiftUI

extension View {
    /// Elevated card: surface fill, medium corners, `m` padding.
    func cubistCard() -> some View {
        padding(CubistSpacing.m)
            .background(CubistTheme.surface, in: RoundedRectangle(cornerRadius: CubistCornerRadius.medium))
    }
}
