//
//  ContentView.swift
//  Cubist
//
//  Created by Qualtech on 16/05/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Session.startedAt, order: .reverse) private var sessions: [Session]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(sessions) { session in
                    NavigationLink {
                        Text(session.type.displayName)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(session.type.displayName)
                            Text(session.startedAt, format: Date.FormatStyle(date: .numeric, time: .standard))
                                .font(CubistTypography.caption)
                                .foregroundStyle(CubistTheme.textSecondary)
                        }
                    }
                }
                .onDelete(perform: deleteSessions)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: addSession) {
                        Label("Add Session", systemImage: "plus")
                    }
                }
            }
        } detail: {
            Text("Select a session")
        }
    }

    private func addSession() {
        withAnimation {
            let session = Session(type: .pbAttempt, startedAt: Date())
            modelContext.insert(session)
        }
    }

    private func deleteSessions(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(sessions[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Session.self, inMemory: true)
}
