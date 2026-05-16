//
//  RootView.swift
//  Cubist
//

import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    tabLabel("Today", systemImage: "sun.max")
                }

            TrainView()
                .tabItem {
                    tabLabel("Train", systemImage: "bolt")
                }

            HistoryView()
                .tabItem {
                    tabLabel("History", systemImage: "square.grid.3x3")
                }
        }
        .tint(CubistTheme.accent)
    }

    private func tabLabel(_ title: String, systemImage: String) -> some View {
        Label {
            Text(title)
                .font(CubistTypography.caption)
        } icon: {
            Image(systemName: systemImage)
        }
    }
}

#Preview {
    RootView()
        .preferredColorScheme(.dark)
        .accentColor(CubistTheme.accent)
}
