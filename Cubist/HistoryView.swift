//
//  HistoryView.swift
//  Cubist
//

import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Session.startedAt, order: .reverse) private var sessions: [Session]

    private var completedSessions: [Session] {
        sessions.filter { $0.endedAt != nil }
    }

    var body: some View {
        NavigationStack {
            Group {
                if completedSessions.isEmpty {
                    emptyState
                } else {
                    sessionList
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(CubistTheme.background)
            .navigationBarHidden(true)
        }
        .tint(CubistTheme.accent)
        .preferredColorScheme(.dark)
    }

    private var sessionList: some View {
        VStack(alignment: .leading, spacing: CubistSpacing.m) {
            Text("History")
                .font(CubistTypography.displayMedium)
                .foregroundStyle(CubistTheme.textPrimary)

            List {
                ForEach(completedSessions) { session in
                    NavigationLink {
                        SessionDetailView(session: session)
                    } label: {
                        sessionRow(session)
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(
                        EdgeInsets(
                            top: CubistSpacing.s,
                            leading: CubistSpacing.m,
                            bottom: CubistSpacing.s,
                            trailing: CubistSpacing.m
                        )
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            modelContext.delete(session)
                            try? modelContext.save()
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(CubistTheme.background)
            .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, CubistSpacing.m)
        .padding(.top, CubistSpacing.m)
        .padding(.bottom, CubistSpacing.xxl)
    }

    private var emptyState: some View {
        VStack(spacing: CubistSpacing.s) {
            Text("No sessions yet")
                .font(CubistTypography.caption)
                .foregroundStyle(CubistTheme.textTertiary)

            Text("Start one from the Train tab")
                .font(CubistTypography.body)
                .foregroundStyle(CubistTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func sessionRow(_ session: Session) -> some View {
        HStack(spacing: CubistSpacing.m) {
            sessionIcon(for: session.type)

            VStack(alignment: .leading, spacing: CubistSpacing.xs) {
                Text(session.type.displayName)
                    .font(CubistTypography.bodyLarge)
                    .foregroundStyle(CubistTheme.textPrimary)

                Text(sessionSubtitle(session))
                    .font(CubistTypography.caption)
                    .foregroundStyle(CubistTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(CubistTheme.textTertiary)
        }
        .contentShape(Rectangle())
    }

    private func sessionIcon(for type: SessionType) -> some View {
        Image(systemName: type == .pbAttempt ? "sun.max" : "bolt.fill")
            .font(.body.weight(.medium))
            .foregroundStyle(CubistTheme.accent)
            .frame(width: 36, height: 36)
            .background(
                CubistTheme.accentSubdued,
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
    }

    private func sessionSubtitle(_ session: Session) -> String {
        let date = HistoryDateFormatting.relativeString(for: session.startedAt)
        let count = "\(session.orderedSolves.count) solves"
        let best = session.best.map { TimerEngine.format($0) } ?? "—"
        return [date, count, best].joined(separator: " · ")
    }
}

// MARK: - Date formatting

private enum HistoryDateFormatting {
    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    static func relativeString(for date: Date) -> String {
        relativeFormatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: [Session.self, Solve.self], inMemory: true)
        .preferredColorScheme(.dark)
}
