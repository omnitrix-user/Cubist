//
//  TrainView.swift
//  Cubist
//

import SwiftUI

struct TrainView: View {
    var body: some View {
        NavigationStack {
            Text("Train")
                .font(CubistTypography.displayMedium)
                .foregroundStyle(CubistTheme.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(CubistTheme.background)
        }
    }
}

#Preview {
    TrainView()
        .preferredColorScheme(.dark)
}
