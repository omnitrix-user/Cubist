//
//  CubistApp.swift
//  Cubist
//
//  Created by Qualtech on 16/05/26.
//

import SwiftUI
import SwiftData

@main
struct CubistApp: App {
    let sharedModelContainer: ModelContainer
    @StateObject private var sessionManager: SessionManager

    init() {
        let schema = Schema([
            Session.self,
            Solve.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            sharedModelContainer = container
            _sessionManager = StateObject(
                wrappedValue: SessionManager(modelContext: ModelContext(container))
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .accentColor(CubistTheme.accent)
                .environmentObject(sessionManager)
        }
        .modelContainer(sharedModelContainer)
    }
}
