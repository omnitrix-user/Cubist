//
//  SessionSummaryView.swift
//  Cubist
//

import SwiftData
import SwiftUI

/// Post-session summary (full UI in a follow-up).
struct SessionSummaryView: View {
    @EnvironmentObject private var sessionManager: SessionManager
    @Environment(\.dismiss) private var dismiss

    let session: Session

    var body: some View {
        NavigationStack {
            VStack(spacing: CubistSpacing.m) {
                Text(session.type.displayName)
                    .font(CubistTypography.displayMedium)
                    .foregroundStyle(CubistTheme.textPrimary)

                Text("\(session.orderedSolves.count) solves")
                    .font(CubistTypography.body)
                    .foregroundStyle(CubistTheme.textSecondary)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(CubistTheme.background)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        sessionManager.dismissSummary()
                        dismiss()
                    }
                    .foregroundStyle(CubistTheme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
