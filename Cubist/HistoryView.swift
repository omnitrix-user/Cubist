//
//  HistoryView.swift
//  Cubist
//

import SwiftUI

struct HistoryView: View {
    var body: some View {
        NavigationStack {
            Text("History")
                .font(CubistTypography.displayMedium)
                .foregroundStyle(CubistTheme.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(CubistTheme.background)
        }
    }
}

#Preview {
    HistoryView()
        .preferredColorScheme(.dark)
}
