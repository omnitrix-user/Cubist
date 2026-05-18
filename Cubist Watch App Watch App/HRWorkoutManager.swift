//
//  HRWorkoutManager.swift
//  Cubist Watch App Watch App
//

import Combine
import Foundation
import HealthKit

@MainActor
final class HRWorkoutManager: NSObject, ObservableObject {
    @Published private(set) var currentHR: Int?
    @Published private(set) var isRunning = false

    weak var connectivityManager: WatchConnectivityManager?

    private let healthStore = HKHealthStore()
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?

    private var heartRateType: HKQuantityType? {
        HKQuantityType.quantityType(forIdentifier: .heartRate)
    }

    func start() {
        guard let heartRateType else { return }
        healthStore.requestAuthorization(toShare: [], read: [heartRateType]) { [weak self] success, _ in
            guard let self, success else { return }
            Task { @MainActor in
                self.beginWorkout()
            }
        }
    }

    func stop() {
        guard let workoutSession, let workoutBuilder else {
            isRunning = false
            currentHR = nil
            return
        }

        let endDate = Date()
        workoutBuilder.endCollection(withEnd: endDate) { [weak self] _, _ in
            workoutSession.end()
            workoutBuilder.finishWorkout { [weak self] _, _ in
                Task { @MainActor in
                    self?.tearDownWorkout()
                }
            }
        }
    }

    private func beginWorkout() {
        guard let heartRateType else { return }

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .other
        configuration.locationType = .indoor

        do {
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            session.delegate = self
            builder.delegate = self

            workoutSession = session
            workoutBuilder = builder

            session.prepare()
            let startDate = Date()
            session.startActivity(with: startDate)
            builder.beginCollection(withStart: startDate) { [weak self] success, _ in
                Task { @MainActor in
                    self?.isRunning = success
                }
            }
        } catch {
            #if DEBUG
            print("HRWorkoutManager beginWorkout failed: \(error.localizedDescription)")
            #endif
            tearDownWorkout()
        }
    }

    private func tearDownWorkout() {
        workoutSession = nil
        workoutBuilder = nil
        isRunning = false
        currentHR = nil
    }

    private func processHeartRate(from builder: HKLiveWorkoutBuilder) {
        guard let heartRateType,
              let statistics = builder.statistics(for: heartRateType),
              let quantity = statistics.mostRecentQuantity()
        else { return }

        let bpm = Int(quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute())))
        guard bpm > 0 else { return }

        currentHR = bpm
        let timestamp = Date()
        connectivityManager?.sendHRSample(bpm: bpm, timestamp: timestamp)
    }
}

extension HRWorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(
        _ workoutBuilder: HKLiveWorkoutBuilder,
        didCollectDataOf collectedTypes: Set<HKSampleType>
    ) {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate),
              collectedTypes.contains(heartRateType)
        else { return }

        Task { @MainActor in
            processHeartRate(from: workoutBuilder)
        }
    }
}

extension HRWorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        Task { @MainActor in
            isRunning = toState == .running || toState == .paused
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Task { @MainActor in
            tearDownWorkout()
        }
    }
}
