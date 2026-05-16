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
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Session.self,
            Solve.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .accentColor(CubistTheme.accent)
        }
        .modelContainer(sharedModelContainer)
    }
}
