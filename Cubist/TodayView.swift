//
//  TodayView.swift
//  Cubist
//

import SwiftUI

struct TodayView: View {
    var body: some View {
        NavigationStack {
            Text("Today")
                .font(CubistTypography.displayMedium)
                .foregroundStyle(CubistTheme.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(CubistTheme.background)
        }
    }
}

#Preview {
    TodayView()
        .preferredColorScheme(.dark)
}
