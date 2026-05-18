//
//  SessionSummaryView.swift
//  Cubist
//

import SwiftData
import SwiftUI

struct SessionSummaryView: View {
    @EnvironmentObject private var sessionManager: SessionManager

    let session: Session

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("SESSION COMPLETE")
                    .cubistCaption()
                    .foregroundStyle(CubistTheme.textTertiary)
                    .frame(maxWidth: .infinity)

                Text(session.type.displayName)
                    .font(CubistTypography.displayMedium)
                    .foregroundStyle(CubistTheme.accent)
                    .padding(.top, CubistSpacing.m)

                statCardsRow
                    .padding(.top, CubistSpacing.m)

                Text("SOLVES")
                    .cubistCaption()
                    .foregroundStyle(CubistTheme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, CubistSpacing.l)
                    .padding(.bottom, CubistSpacing.s)

                VStack(spacing: CubistSpacing.s) {
                    ForEach(session.orderedSolves, id: \.id) { solve in
                        solveRow(solve)
                    }
                }
            }
            .padding(.horizontal, CubistSpacing.m)
            .padding(.top, CubistSpacing.xl)
            .padding(.bottom, CubistSpacing.xxl)
        }
        .background(CubistTheme.background)
        .safeAreaInset(edge: .bottom) {
            Button {
                sessionManager.dismissSummary()
            } label: {
                Text("Done")
                    .font(CubistTypography.bodyLarge)
                    .foregroundStyle(CubistTheme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CubistSpacing.m)
                    .background(CubistTheme.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, CubistSpacing.m)
            .padding(.vertical, CubistSpacing.m)
            .background(CubistTheme.background)
        }
        .preferredColorScheme(.dark)
    }

    private var statCardsRow: some View {
        HStack(spacing: CubistSpacing.xs) {
            statCard(label: "BEST", value: formattedStat(session.best))
            statCard(label: "MEAN", value: formattedStat(session.mean))
            ao5Card
        }
    }

    private var ao5Card: some View {
        let hasAO5 = session.orderedSolves.count >= 5
        return statCard(
            label: "AO5",
            value: hasAO5 ? formattedStat(session.ao5) : "—",
            valueColor: hasAO5 ? CubistTheme.textPrimary : CubistTheme.textTertiary
        )
    }

    private func statCard(label: String, value: String, valueColor: Color = CubistTheme.textPrimary) -> some View {
        VStack(alignment: .leading, spacing: CubistSpacing.xs) {
            Text(label)
                .cubistCaption()
                .foregroundStyle(CubistTheme.textTertiary)

            Text(value)
                .font(CubistTypography.displaySmall)
                .foregroundStyle(valueColor)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cubistCard()
    }

    private func formattedStat(_ time: TimeInterval?) -> String {
        guard let time else { return "—" }
        return TimerEngine.format(time)
    }

    private func solveRow(_ solve: Solve) -> some View {
        HStack(spacing: CubistSpacing.s) {
            Text("\(solve.index + 1)")
                .font(CubistTypography.caption)
                .foregroundStyle(CubistTheme.textTertiary)
                .frame(width: 20, alignment: .leading)

            solvePenaltyBadge(solve.penalty)

            Spacer(minLength: CubistSpacing.s)

            Text(solveTimeLabel(solve))
                .font(CubistTypography.bodyLarge)
                .foregroundStyle(CubistTheme.textPrimary)
        }
        .padding(.vertical, CubistSpacing.xs)
    }

    @ViewBuilder
    private func solvePenaltyBadge(_ penalty: Penalty) -> some View {
        switch penalty {
        case .none:
            EmptyView()
        case .plusTwo:
            Text("+2")
                .font(CubistTypography.caption)
                .foregroundStyle(CubistTheme.accent)
        case .dnf:
            Text("DNF")
                .font(CubistTypography.caption)
                .foregroundStyle(Color.red.opacity(0.85))
        }
    }

    private func solveTimeLabel(_ solve: Solve) -> String {
        if solve.penalty == .dnf { return "DNF" }
        guard let time = solve.effectiveTime else { return "DNF" }
        return TimerEngine.format(time)
    }
}

#Preview {
    SessionSummaryView(session: Session(type: .pbAttempt, startedAt: .now))
        .environmentObject(
            SessionManager(modelContext: try! ModelContainer(
                for: Session.self, Solve.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            ).mainContext)
        )
        .preferredColorScheme(.dark)
}
