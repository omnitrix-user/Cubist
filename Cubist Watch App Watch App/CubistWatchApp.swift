//
//  CubistWatchApp.swift
//  Cubist Watch App Watch App
//

import SwiftUI

@main
struct CubistWatchApp: App {
    @StateObject private var connectivity: WatchConnectivityManager
    @StateObject private var hrWorkout: HRWorkoutManager

    init() {
        let connectivity = WatchConnectivityManager()
        let hrWorkout = HRWorkoutManager()
        connectivity.hrWorkoutManager = hrWorkout
        hrWorkout.connectivityManager = connectivity
        _connectivity = StateObject(wrappedValue: connectivity)
        _hrWorkout = StateObject(wrappedValue: hrWorkout)
    }

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environmentObject(connectivity)
                .environmentObject(hrWorkout)
                .preferredColorScheme(.dark)
        }
    }
}
