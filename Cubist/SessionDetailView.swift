//
//  SessionDetailView.swift
//  Cubist
//

import SwiftUI

/// Session detail placeholder — full UI in a follow-up.
struct SessionDetailView: View {
    let session: Session

    var body: some View {
        VStack(spacing: CubistSpacing.m) {
            Text(session.startedAt.formatted(date: .abbreviated, time: .shortened))
                .font(CubistTypography.body)
                .foregroundStyle(CubistTheme.textSecondary)

            Text("\(session.orderedSolves.count) solves")
                .font(CubistTypography.displaySmall)
                .foregroundStyle(CubistTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CubistTheme.background)
        .navigationTitle(session.type.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }
}
